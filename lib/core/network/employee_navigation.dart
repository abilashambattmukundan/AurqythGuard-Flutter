import 'package:flutter_riverpod/flutter_riverpod.dart';

const fieldEmployeeFallbackModules=<String>{
  'overview','attendance','customers-visits','tasks','expenses',
  'privacy','leave','daily-reports','notifications','my-requests',
  'routes','activity','schedules','employee-onboarding',
  'my-payslips','my-documents','tickets',
};

/// No employee navigation endpoint exists in the current backend contract.
/// Keep navigation local; every protected operation is still authorized by API.
final employeeModuleIdsProvider=FutureProvider<Set<String>>((ref) async => fieldEmployeeFallbackModules);
