import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as crypto;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:pointycastle/export.dart' as pc;
import 'package:sqflite/sqflite.dart';

/// Crash-safe, ordered attendance queue.
///
/// SQLite transactions make enqueue and acknowledgement atomic across app
/// isolates/processes. New payloads use AES-256-GCM authenticated encryption;
/// the encryption key is held in platform secure storage. Legacy CBC payloads
/// remain readable for upgrade compatibility. The server must
/// enforce idempotency because a process can terminate after a successful
/// HTTP response but before the local acknowledgement commits.
class AttendanceOutbox {
  AttendanceOutbox(
    this.storage, {
    String? databasePath,
  }) : _databasePath = databasePath;

  final FlutterSecureStorage storage;
  final String? _databasePath;

  static const _databaseName = 'aurqythguard_attendance_outbox.db';
  static const _legacyKeyName = 'attendance_outbox_aes256_key_v1';
  static const _authenticatedKeyName = 'attendance_outbox_aes256_gcm_key_v2';
  static const _table = 'attendance_events';

  Database? _database;
  Future<void> _tail = Future<void>.value();

  Future<T> _exclusive<T>(Future<T> Function() operation) async {
    final previous = _tail;
    final release = Completer<void>();
    _tail = release.future;
    await previous;
    try {
      return await operation();
    } finally {
      release.complete();
    }
  }

  Future<Database> _db() async {
    if (_database != null && _database!.isOpen) return _database!;
    final path = _databasePath ??
        p.join(await getDatabasesPath(), _databaseName);
    _database = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await db.execute('PRAGMA journal_mode = WAL');
        await db.execute('PRAGMA synchronous = FULL');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            sequence INTEGER PRIMARY KEY AUTOINCREMENT,
            idempotency_key TEXT NOT NULL UNIQUE,
            event TEXT NOT NULL,
            encrypted_payload TEXT NOT NULL,
            queued_at TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_attendance_events_queue ON $_table(sequence)',
        );
      },
    );
    return _database!;
  }

  Future<crypto.Key> _legacyEncryptionKey() async {
    final encoded = await storage.read(key: _legacyKeyName);
    if (encoded == null || encoded.isEmpty) {
      throw StateError('Legacy attendance outbox key is unavailable.');
    }
    final key = crypto.Key.fromBase64(encoded);
    if (key.bytes.length != 32) {
      throw StateError('Legacy attendance outbox encryption key is invalid.');
    }
    return key;
  }

  Future<Uint8List> _authenticatedEncryptionKey() async {
    var encoded = await storage.read(key: _authenticatedKeyName);
    if (encoded == null || encoded.isEmpty) {
      final key = crypto.Key.fromSecureRandom(32);
      encoded = key.base64;
      await storage.write(key: _authenticatedKeyName, value: encoded);
    }
    final key = crypto.Key.fromBase64(encoded);
    if (key.bytes.length != 32) {
      throw StateError('Attendance outbox authenticated encryption key is invalid.');
    }
    return Uint8List.fromList(key.bytes);
  }

  Future<String> _encryptPayload(Map<String, dynamic> payload) async {
    final key = await _authenticatedEncryptionKey();
    final nonce = crypto.IV.fromSecureRandom(12).bytes;
    final cipher = pc.GCMBlockCipher(pc.AESEngine())
      ..init(true, pc.AEADParameters(
        pc.KeyParameter(key),
        128,
        nonce,
        Uint8List(0),
      ));
    final encryptedAndTag = cipher.process(
      Uint8List.fromList(utf8.encode(jsonEncode(payload))),
    );
    return jsonEncode({
      'version': 2,
      'algorithm': 'A256GCM',
      'nonce': base64Encode(nonce),
      'ciphertextAndTag': base64Encode(encryptedAndTag),
    });
  }

  Future<Map<String, dynamic>> _decryptPayload(String value) async {
    final envelope = jsonDecode(value) as Map<String, dynamic>;
    final version = envelope['version'];
    late final String plaintext;
    if (version == 2 && envelope['algorithm'] == 'A256GCM') {
      final nonce = base64Decode(envelope['nonce'] as String);
      final ciphertextAndTag = base64Decode(envelope['ciphertextAndTag'] as String);
      if (nonce.length != 12 || ciphertextAndTag.length < 16) {
        throw const FormatException('Attendance payload envelope is invalid.');
      }
      final cipher = pc.GCMBlockCipher(pc.AESEngine())
        ..init(false, pc.AEADParameters(
          pc.KeyParameter(await _authenticatedEncryptionKey()),
          128,
          nonce,
          Uint8List(0),
        ));
      // GCM authentication is verified by PointyCastle during process().
      plaintext = utf8.decode(cipher.process(ciphertextAndTag));
    } else {
      // Read the previous AES-CBC envelope so existing offline events survive
      // the application upgrade. All newly enqueued events use AES-GCM.
      final iv = crypto.IV.fromBase64(envelope['iv'] as String);
      final encrypted = crypto.Encrypted.fromBase64(
        envelope['ciphertext'] as String,
      );
      final encrypter = crypto.Encrypter(
        crypto.AES(
          await _legacyEncryptionKey(),
          mode: crypto.AESMode.cbc,
          padding: 'PKCS7',
        ),
      );
      plaintext = encrypter.decrypt(encrypted, iv: iv);
    }
    final decoded = jsonDecode(plaintext);
    if (decoded is! Map) {
      throw const FormatException('Attendance payload must be an object.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  Future<List<Map<String, dynamic>>> pending() => _exclusive(() async {
        final rows = await (await _db()).query(
          _table,
          orderBy: 'sequence ASC',
        );
        final result = <Map<String, dynamic>>[];
        for (final row in rows) {
          result.add({
            'idempotencyKey': row['idempotency_key'],
            'event': row['event'],
            'payload': await _decryptPayload(
              row['encrypted_payload'] as String,
            ),
            'queuedAt': row['queued_at'],
          });
        }
        return result;
      });

  Future<void> enqueue(
    String event,
    Map<String, dynamic> payload, {
    required String idempotencyKey,
  }) =>
      _exclusive(() async {
        if (idempotencyKey.trim().isEmpty) {
          throw ArgumentError.value(
            idempotencyKey,
            'idempotencyKey',
            'Must not be empty.',
          );
        }
        final db = await _db();
        final encrypted = await _encryptPayload(payload);
        await db.transaction((txn) async {
          await txn.insert(
            _table,
            {
              'idempotency_key': idempotencyKey,
              'event': event,
              'encrypted_payload': encrypted,
              'queued_at': DateTime.now().toUtc().toIso8601String(),
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        });
      });

  Future<int> synchronize(
    Future<void> Function(Map<String, dynamic>) send,
  ) =>
      _exclusive(() async {
        final db = await _db();
        var sent = 0;
        while (true) {
          final rows = await db.query(
            _table,
            orderBy: 'sequence ASC',
            limit: 1,
          );
          if (rows.isEmpty) return sent;
          final row = rows.single;
          final item = <String, dynamic>{
            'idempotencyKey': row['idempotency_key'],
            'event': row['event'],
            'payload': await _decryptPayload(
              row['encrypted_payload'] as String,
            ),
            'queuedAt': row['queued_at'],
          };
          // Do not remove an event unless the server acknowledges it. A
          // failure leaves this event and all later events in their order.
          await send(item);
          final deleted = await db.delete(
            _table,
            where: 'sequence = ? AND idempotency_key = ?',
            whereArgs: [row['sequence'], row['idempotency_key']],
          );
          if (deleted != 1) {
            throw StateError('Attendance outbox acknowledgement was lost.');
          }
          sent++;
        }
      });

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) await db.close();
  }
}

/// Small completion primitive used to serialize operations without depending
/// on process-local queue state for persistence correctness.
