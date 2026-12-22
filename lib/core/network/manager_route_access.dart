import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/session_store.dart';

/// Client-side navigation guard for manager-only screens.
///
/// This is a presentation gate only. Every manager API continues to enforce
/// the corresponding server-side permission policy.
const Map<String, Set<String>> managerRoutePermissions = {
  '/manager-dashboard': {'employee.manage', 'request.manage', 'schedule.manage', 'schedule.review', 'leave.review', 'attendance.review'},
  '/manager-approvals': {'request.manage', 'leave.review', 'attendance.review', 'expense.manage'},
  '/manager-workforce': {'employee.manage', 'employee.read'},
  '/manager-assignments': {'employee.manage', 'task.manage'},
  '/manager-schedules': {'schedule.manage', 'schedule.review'},
  '/manager-schedule-exceptions': {'schedule.manage', 'schedule.review'},
};

Set<String> parsePermissionCodes(Map<String, dynamic>? profile) {
  final raw = profile?['permissions'];
  if (raw is! List) return const <String>{};
  return raw.whereType<String>().map((value) => value.trim()).where((value) => value.isNotEmpty).toSet();
}

bool hasManagerRouteAccess(String path, Set<String> permissionCodes) {
  final requiredAny = managerRoutePermissions[path];
  if (requiredAny == null) return true;
  return requiredAny.any(permissionCodes.contains);
}

final managerPermissionCodesProvider = FutureProvider<Set<String>>((ref) async {
  final profile = await SessionStore().readProfile();
  return parsePermissionCodes(profile);
});
