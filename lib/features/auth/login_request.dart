Map<String, dynamic> buildMobileLoginPayload({
  required String tenantCode,
  required String email,
  required String password,
  String? mfaCode,
}) => {
  'tenantCode': tenantCode.trim().toUpperCase(),
  'email': email.trim(),
  'password': password,
  'mfaCode': (mfaCode ?? '').trim().isEmpty ? null : (mfaCode ?? '').trim(),
};
