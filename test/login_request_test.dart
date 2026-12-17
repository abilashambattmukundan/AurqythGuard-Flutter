import 'package:flutter_test/flutter_test.dart';
import 'package:aurqythguard/features/auth/login_request.dart';

void main() {
  group('buildMobileLoginPayload', () {
    test('sends tenant code and normalized email with no MFA code by default', () {
      final payload = buildMobileLoginPayload(
        tenantCode: ' acme ',
        email: ' employee@example.com ',
        password: 'secret-password',
      );
      expect(payload['tenantCode'], 'ACME');
      expect(payload['email'], 'employee@example.com');
      expect(payload['password'], 'secret-password');
      expect(payload['mfaCode'], isNull);
    });

    test('includes a supplied authenticator or recovery code', () {
      final payload = buildMobileLoginPayload(
        tenantCode: 'acme',
        email: 'employee@example.com',
        password: 'secret-password',
        mfaCode: ' 123456 ',
      );
      expect(payload['mfaCode'], '123456');
    });
  });
}
