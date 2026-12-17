import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class AttendanceOutbox {
  AttendanceOutbox(this.storage);
  final FlutterSecureStorage storage;
  static const _key = 'encrypted_attendance_outbox_v1';
  final _uuid = const Uuid();

  Future<List<Map<String, dynamic>>> pending() async {
    final raw = await storage.read(key: _key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List;
      return decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      // Never silently overwrite unreadable offline evidence.
      rethrow;
    }
  }

  Future<void> enqueue(String event, Map<String, dynamic> payload) async {
    final items = await pending();
    items.add({
      'idempotencyKey': _uuid.v4(),
      'event': event,
      'payload': payload,
      'queuedAt': DateTime.now().toUtc().toIso8601String(),
    });
    await storage.write(key: _key, value: jsonEncode(items));
  }

  Future<int> synchronize(Future<void> Function(Map<String, dynamic>) send) async {
    final items = await pending();
    final remaining = <Map<String, dynamic>>[];
    var sent = 0;
    for (final item in items) {
      try {
        await send(item);
        sent++;
      } catch (_) {
        remaining.add(item);
      }
    }
    await storage.write(key: _key, value: jsonEncode(remaining));
    return sent;
  }
}
