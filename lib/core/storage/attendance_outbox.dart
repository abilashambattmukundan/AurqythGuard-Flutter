import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as crypto;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'attendance_payload_cipher.dart';
import 'package:sqflite/sqflite.dart';

/// Crash-safe, ordered attendance queue.
///
/// SQLite transactions make each enqueue and acknowledgement atomic.
/// The in-instance queue serializes calls made through this object; concurrent
/// app processes can still race to send the same head item, so the backend must
/// enforce idempotency. New payloads use AES-256-GCM authenticated encryption;
/// the key is held in platform secure storage. Legacy CBC payloads remain
/// readable for upgrade compatibility.
class AttendanceOutbox {
  AttendanceOutbox(
    this.storage, {
    String? databasePath,
    AttendanceOutboxKeyStore? keyStore,
    Future<Database> Function(String path)? databaseOpener,
  })  : _databasePath = databasePath,
        _keyStore = keyStore ?? FlutterSecureAttendanceOutboxKeyStore(storage),
        _databaseOpener = databaseOpener;

  final FlutterSecureStorage storage;
  final String? _databasePath;
  final AttendanceOutboxKeyStore _keyStore;
  final Future<Database> Function(String path)? _databaseOpener;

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
    final opener = _databaseOpener ?? ((value) => openDatabase(value));
    _database = await opener(path);
    await _database!.execute('PRAGMA foreign_keys = ON');
    await _database!.execute('PRAGMA journal_mode = WAL');
    await _database!.execute('PRAGMA synchronous = FULL');
    if ((await _database!.getVersion()) == 0) {
      await _database!.transaction((txn) async {
        await txn.execute('''
          CREATE TABLE IF NOT EXISTS $_table (
            sequence INTEGER PRIMARY KEY AUTOINCREMENT,
            idempotency_key TEXT NOT NULL UNIQUE,
            event TEXT NOT NULL,
            encrypted_payload TEXT NOT NULL,
            queued_at TEXT NOT NULL
          )
        ''');
        await txn.execute(
          'CREATE INDEX IF NOT EXISTS idx_attendance_events_queue ON $_table(sequence)',
        );
      });
      await _database!.setVersion(1);
    }
    return _database!;
  }


  Future<crypto.Key> _legacyEncryptionKey() async {
    final encoded = await _keyStore.read(_legacyKeyName);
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
    var encoded = await _keyStore.read(_authenticatedKeyName);
    if (encoded == null || encoded.isEmpty) {
      final key = crypto.Key.fromSecureRandom(32);
      encoded = key.base64;
      await _keyStore.write(_authenticatedKeyName, encoded);
    }
    final key = crypto.Key.fromBase64(encoded);
    if (key.bytes.length != 32) {
      throw StateError('Attendance outbox authenticated encryption key is invalid.');
    }
    return Uint8List.fromList(key.bytes);
  }

  Future<String> _encryptPayload(
    Map<String, dynamic> payload, {
    required String event,
    required String idempotencyKey,
  }) async {
    // Bind the indexed SQLite metadata to the authenticated ciphertext. The
    // columns remain searchable, but any local tampering is detected on read.
    return AttendancePayloadCipher(await _authenticatedEncryptionKey()).encrypt({
      '__outboxMetadata': {
        'event': event,
        'idempotencyKey': idempotencyKey,
      },
      'payload': payload,
    });
  }

  Future<Map<String, dynamic>> _decryptPayload(
    String value, {
    required String event,
    required String idempotencyKey,
  }) async {
    final envelope = jsonDecode(value) as Map<String, dynamic>;
    Map<String, dynamic> decodedPayload;
    if (envelope['version'] == 2 && envelope['algorithm'] == 'A256GCM') {
      final decoded = AttendancePayloadCipher(await _authenticatedEncryptionKey()).decrypt(value);
      final metadata = decoded['__outboxMetadata'];
      if (metadata is! Map ||
          metadata['event'] != event ||
          metadata['idempotencyKey'] != idempotencyKey ||
          decoded['payload'] is! Map) {
        throw const FormatException('Attendance outbox metadata authentication failed.');
      }
      return Map<String, dynamic>.from(decoded['payload'] as Map);
    }

    // Read the previous AES-CBC envelope so existing offline events survive
    // the application upgrade. All newly enqueued events use AES-GCM.
    final iv = crypto.IV.fromBase64(envelope['iv'] as String);
    final encrypted = crypto.Encrypted.fromBase64(envelope['ciphertext'] as String);
    final encrypter = crypto.Encrypter(
      crypto.AES(
        await _legacyEncryptionKey(),
        mode: crypto.AESMode.cbc,
        padding: 'PKCS7',
      ),
    );
    final plaintext = encrypter.decrypt(encrypted, iv: iv);
    final decoded = jsonDecode(plaintext);
    if (decoded is! Map) {
      throw const FormatException('Attendance payload must be an object.');
    }
    decodedPayload = Map<String, dynamic>.from(decoded);
    return decodedPayload;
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
              event: row['event'] as String,
              idempotencyKey: row['idempotency_key'] as String,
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
        await db.transaction((txn) async {
          // Key creation occurs while SQLite owns the write transaction, so
          // concurrent instances cannot race and persist different first keys.
          final encrypted = await _encryptPayload(
            payload,
            event: event,
            idempotencyKey: idempotencyKey,
          );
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
              event: row['event'] as String,
              idempotencyKey: row['idempotency_key'] as String,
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


abstract interface class AttendanceOutboxKeyStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class FlutterSecureAttendanceOutboxKeyStore implements AttendanceOutboxKeyStore {
  const FlutterSecureAttendanceOutboxKeyStore(this.storage);
  final FlutterSecureStorage storage;

  @override
  Future<String?> read(String key) => storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      storage.write(key: key, value: value);
}
