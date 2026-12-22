import 'dart:io';

import 'package:aurqythguard/core/storage/attendance_outbox.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('AttendanceOutbox SQLite durability', () {
    late Directory directory;
    late String databasePath;
    late MemoryKeyStore keys;

    AttendanceOutbox createOutbox() => AttendanceOutbox(
          const FlutterSecureStorage(),
          databasePath: databasePath,
          keyStore: keys,
          databaseOpener: (path) => databaseFactoryFfi.openDatabase(path),
        );

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('aurqyth-outbox-test-');
      databasePath = p.join(directory.path, 'outbox.db');
      keys = MemoryKeyStore();
    });

    tearDown(() async {
      if (await directory.exists()) await directory.delete(recursive: true);
    });

    test('survives close and reopen without persisting plaintext payloads', () async {
      final first = createOutbox();
      await first.enqueue('CheckIn', {
        'eventType': 'CheckIn',
        'privateEvidence': 'sensitive-location-evidence',
      }, idempotencyKey: 'restart-event-1');
      await first.close();

      final raw = await databaseFactoryFfi.openDatabase(databasePath);
      final rows = await raw.rawQuery('SELECT encrypted_payload FROM attendance_events');
      expect(rows, hasLength(1));
      expect(rows.single['encrypted_payload'], isNot(contains('sensitive-location-evidence')));
      await raw.close();

      final reopened = createOutbox();
      final pending = await reopened.pending();
      expect(pending, hasLength(1));
      expect(pending.single['idempotencyKey'], 'restart-event-1');
      expect((pending.single['payload'] as Map)['privateEvidence'], 'sensitive-location-evidence');
      await reopened.close();
    });

    test('deduplicates concurrent writes from separate outbox instances', () async {
      final first = createOutbox();
      final second = createOutbox();
      await Future.wait([
        first.enqueue('CheckIn', {'eventType': 'CheckIn', 'writer': 'first'},
            idempotencyKey: 'same-idempotency-key'),
        second.enqueue('CheckIn', {'eventType': 'CheckIn', 'writer': 'second'},
            idempotencyKey: 'same-idempotency-key'),
      ]);

      final pending = await first.pending();
      expect(pending, hasLength(1));
      expect(pending.single['idempotencyKey'], 'same-idempotency-key');
      await first.close();
      await second.close();
    });

    test('detects tampering with indexed event metadata', () async {
      final outbox = createOutbox();
      await outbox.enqueue(
        'CheckIn',
        {'eventType': 'CheckIn', 'privateEvidence': 'bound-to-event'},
        idempotencyKey: 'metadata-bound-1',
      );
      final raw = await databaseFactoryFfi.openDatabase(databasePath);
      await raw.update(
        'attendance_events',
        {'event': 'CheckOut'},
        where: 'idempotency_key = ?',
        whereArgs: ['metadata-bound-1'],
      );
      await raw.close();

      await expectLater(outbox.pending(), throwsA(isA<FormatException>()));
      await outbox.close();
    });

    test('detects tampering with indexed idempotency metadata', () async {
      final outbox = createOutbox();
      await outbox.enqueue(
        'CheckIn',
        {'eventType': 'CheckIn'},
        idempotencyKey: 'metadata-bound-2',
      );
      final raw = await databaseFactoryFfi.openDatabase(databasePath);
      await raw.update(
        'attendance_events',
        {'idempotency_key': 'attacker-replaced-key'},
        where: 'idempotency_key = ?',
        whereArgs: ['metadata-bound-2'],
      );
      await raw.close();

      await expectLater(outbox.pending(), throwsA(isA<FormatException>()));
      await outbox.close();
    });

    test('keeps the failed head and later events in order until acknowledged', () async {
      final outbox = createOutbox();
      await outbox.enqueue('CheckIn', {'eventType': 'CheckIn'},
          idempotencyKey: 'ordered-1');
      await outbox.enqueue('CheckOut', {'eventType': 'CheckOut'},
          idempotencyKey: 'ordered-2');

      await expectLater(
        outbox.synchronize((item) async {
          throw StateError('simulated server outage');
        }),
        throwsStateError,
      );
      var pending = await outbox.pending();
      expect(pending.map((x) => x['idempotencyKey']).toList(),
          ['ordered-1', 'ordered-2']);

      final delivered = <String>[];
      final count = await outbox.synchronize((item) async {
        delivered.add(item['idempotencyKey'] as String);
      });
      expect(count, 2);
      expect(delivered, ['ordered-1', 'ordered-2']);
      pending = await outbox.pending();
      expect(pending, isEmpty);
      await outbox.close();
    });
  });
}

class MemoryKeyStore implements AttendanceOutboxKeyStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }
}
