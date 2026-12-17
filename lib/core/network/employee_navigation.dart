import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_data.dart';

const fieldEmployeeFallbackModules = <String>{
  'overview', 'attendance', 'customers-visits', 'tasks', 'expenses',
  'privacy', 'leave', 'daily-reports', 'notifications', 'my-requests',\n  'routes', 'activity', 'schedules', 'employee-onboarding',
  'my-payslips', 'my-documents', 'tickets',
};

final employeeModuleIdsProvider = FutureProvider<Set<String>>((ref) async {
  final response = await ref.read(apiRepositoryProvider).get('/identity/me/navigation');
  final raw = response['items'];
  if (raw is! List) return fieldEmployeeFallbackModules;
  return raw.whereType<Map>().map((item) {
    final value = item['id'] ?? item['moduleId'] ?? item['key'];
    return value?.toString() ?? '';
  }).where((id) => id.isNotEmpty).toSet();
});
