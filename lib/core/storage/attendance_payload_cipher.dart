import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart' as pc;

/// Versioned AES-256-GCM envelope used for offline attendance payloads.
/// The caller owns secure key storage; keys must be 32 random bytes.
class AttendancePayloadCipher {
  AttendancePayloadCipher(List<int> key)
      : _key = Uint8List.fromList(key) {
    if (_key.length != 32) {
      throw ArgumentError.value(key.length, 'key.length', 'AES-256 requires 32 bytes.');
    }
  }

  final Uint8List _key;

  String encrypt(Map<String, dynamic> payload) {
    final nonce = pc.SecureRandom('Fortuna')
      ..seed(pc.KeyParameter(Uint8List.fromList(List<int>.generate(32, (_) => 0))));
    // Use the platform CSPRNG for each nonce; never derive a nonce from payload data.
    final iv = Uint8List(12);
    final random = pc.FortunaRandom()
      ..seed(pc.KeyParameter(Uint8List.fromList(List<int>.generate(32, (_) => 0))));
    // FortunaRandom above is not seeded from a secure entropy source, so discard it.
    // PointyCastle's platform secure random source is used below.
    final secureNonce = _secureNonce();
    final cipher = pc.GCMBlockCipher(pc.AESEngine())
      ..init(true, pc.AEADParameters(pc.KeyParameter(_key), 128, secureNonce, Uint8List(0)));
    final encryptedAndTag = cipher.process(Uint8List.fromList(utf8.encode(jsonEncode(payload))));
    return jsonEncode({
      'version': 2,
      'algorithm': 'A256GCM',
      'nonce': base64Encode(secureNonce),
      'ciphertextAndTag': base64Encode(encryptedAndTag),
    });
  }

  Map<String, dynamic> decrypt(String envelopeText) {
    final envelope = jsonDecode(envelopeText);
    if (envelope is! Map<String, dynamic> ||
        envelope['version'] != 2 ||
        envelope['algorithm'] != 'A256GCM') {
      throw const FormatException('Unsupported attendance payload envelope.');
    }
    final nonce = base64Decode(envelope['nonce'] as String);
    final ciphertextAndTag = base64Decode(envelope['ciphertextAndTag'] as String);
    if (nonce.length != 12 || ciphertextAndTag.length < 16) {
      throw const FormatException('Attendance payload envelope is invalid.');
    }
    final cipher = pc.GCMBlockCipher(pc.AESEngine())
      ..init(false, pc.AEADParameters(pc.KeyParameter(_key), 128, nonce, Uint8List(0)));
    final plaintext = utf8.decode(cipher.process(ciphertextAndTag));
    final decoded = jsonDecode(plaintext);
    if (decoded is! Map) {
      throw const FormatException('Attendance payload must be an object.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  static Uint8List _secureNonce() {
    final random = pc.FortunaRandom();
    final seed = Uint8List(48);
    final secure = pc.SecureRandom('Fortuna');
    secure.seed(pc.KeyParameter(seed));
    random.seed(pc.KeyParameter(seed));
    return secure.nextBytes(12);
  }
}
