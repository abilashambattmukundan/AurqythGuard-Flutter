import 'dart:convert';

import 'package:aurqythguard/core/storage/attendance_payload_cipher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AttendancePayloadCipher AES-256-GCM', () {
    final key = List<int>.generate(32, (index) => index + 1);
    final payload = <String, dynamic>{
      'eventType': 'CheckIn',
      'occurredAt': '2026-12-22T10:00:00Z',
      'idempotencyKey': 'offline-event-123',
    };

    test('round-trips the complete payload in a versioned envelope', () {
      final cipher = AttendancePayloadCipher(key);
      final envelopeText = cipher.encrypt(payload);
      final envelope = jsonDecode(envelopeText) as Map<String, dynamic>;

      expect(envelope['version'], 2);
      expect(envelope['algorithm'], 'A256GCM');
      expect(cipher.decrypt(envelopeText), payload);
    });

    test('rejects ciphertext or authentication-tag tampering', () {
      final cipher = AttendancePayloadCipher(key);
      final envelope = jsonDecode(cipher.encrypt(payload)) as Map<String, dynamic>;
      final combined = base64Decode(envelope['ciphertextAndTag'] as String);
      combined[0] ^= 0x01;
      final tampered = jsonEncode({
        ...envelope,
        'ciphertextAndTag': base64Encode(combined),
      });

      expect(() => cipher.decrypt(tampered), throwsA(anything));
    });

    test('rejects nonce tampering', () {
      final cipher = AttendancePayloadCipher(key);
      final envelope = jsonDecode(cipher.encrypt(payload)) as Map<String, dynamic>;
      final nonce = base64Decode(envelope['nonce'] as String);
      nonce[0] ^= 0x80;
      final tampered = jsonEncode({...envelope, 'nonce': base64Encode(nonce)});

      expect(() => cipher.decrypt(tampered), throwsA(anything));
    });

    test('rejects a payload encrypted under a different key', () {
      final writer = AttendancePayloadCipher(key);
      final reader = AttendancePayloadCipher(List<int>.filled(32, 0xA5));
      final envelope = writer.encrypt(payload);

      expect(() => reader.decrypt(envelope), throwsA(anything));
    });

    test('rejects unsupported envelope versions and malformed nonce lengths', () {
      final cipher = AttendancePayloadCipher(key);
      expect(
        () => cipher.decrypt(jsonEncode({'version': 1, 'algorithm': 'A256GCM'})),
        throwsFormatException,
      );
      final envelope = jsonDecode(cipher.encrypt(payload)) as Map<String, dynamic>;
      final malformed = jsonEncode({...envelope, 'nonce': base64Encode([1, 2, 3])});

      expect(() => cipher.decrypt(malformed), throwsFormatException);
    });
  });
}
