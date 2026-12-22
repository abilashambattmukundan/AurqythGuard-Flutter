import 'dart:async';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Ordered durable queue for attendance events.
///
/// All read/modify/write operations are serialized within the app process so
/// concurrent check-in/out enqueue and synchronization cannot overwrite one
/// another. Backend idempotency remains mandatory for crash/retry safety.
class AttendanceOutbox {
  AttendanceOutbox(this.storage);
  final FlutterSecureStorage storage;
  static const _key = 'encrypted_attendance_outbox_v1';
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

  Future<List<Map<String, dynamic>>> _readPending() async {
    final raw = await storage.read(key: _key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    final decoded = jsonDecode(raw) as List;
    return decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<List<Map<String, dynamic>>> pending() =>
      _exclusive(_readPending);

  Future<void> enqueue(
    String event,
    Map<String, dynamic> payload, {
    required String idempotencyKey,
  }) => _exclusive(() async {
    if (idempotencyKey.trim().isEmpty) {
      throw ArgumentError.value(idempotencyKey, 'idempotencyKey', 'Must not be empty.');
    }
    final items = await _readPending();
    if (items.any((item) => item['idempotencyKey'] == idempotencyKey)) return;
    items.add({
      'idempotencyKey': idempotencyKey,
      'event': event,
      'payload': payload,
      'queuedAt': DateTime.now().toUtc().toIso8601String(),
    });
    await storage.write(key: _key, value: jsonEncode(items));
  });

  Future<int> synchronize(Future<void> Function(Map<String, dynamic>) send) =>
      _exclusive(() async {
    final items = await _readPending();
    final remaining = <Map<String, dynamic>>[];
    var sent = 0;
    for (var index = 0; index < items.length; index++) {
      final item = items[index];
      try {
        await send(item);
        sent++;
      } catch (_) {
        // Preserve order; a failed check-in must block a later check-out.
        remaining.addAll(items.skip(index));
        break;
      }
    }
    await storage.write(key: _key, value: jsonEncode(remaining));
    return sent;
  });
}
