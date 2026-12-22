import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/config/app_config.dart';
import '../../core/network/employee_navigation.dart';
import '../../core/network/manager_route_access.dart';
import '../workmode/work_mode_gate.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child, required this.location});
  final Widget child;
  final String location;
  static const _destinations = [
    ('/home', 'Home', Icons.grid_view_rounded, 'overview'),
    ('/visits', 'Visits', Icons.location_on_outlined, 'customers-visits'),
    ('/tasks', 'Tasks', Icons.checklist_rounded, 'tasks'),
    ('/more', 'More', Icons.apps_rounded, ''),
    ('/profile', 'Profile', Icons.person_outline_rounded, ''),
  ];
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = ref.watch(employeeModuleIdsProvider).valueOrNull ?? fieldEmployeeFallbackModules;
    final managerPermissions = ref.watch(managerPermissionCodesProvider).valueOrNull ?? const <String>{};
    final destinations = _destinations.where((d) => d.$4.isEmpty || allowed.contains(d.$4)).toList();
    const routeModules = <String, String>{
      '/home': 'overview', '/attendance': 'attendance', '/visits': 'customers-visits',
      '/tasks': 'tasks', '/requests': 'my-requests', '/payslips': 'my-payslips',
      '/documents': 'my-documents', '/support': 'tickets', '/notifications': 'notifications',
      '/expenses': 'expenses', '/daily-reports': 'daily-reports', '/routes': 'routes',
      '/activity': 'activity', '/onboarding': 'employee-onboarding', '/privacy': 'privacy',
      '/schedules': 'schedules', '/leave': 'leave',
    };
    final requiredModule = routeModules[location];
    final hasAccess = (requiredModule == null || allowed.contains(requiredModule)) &&
        hasManagerRouteAccess(location, managerPermissions);
    final selected = destinations.indexWhere((d) => d.$1 == location);
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(width: 30, height: 30, decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            gradient: const LinearGradient(colors: [AppColors.cyanBright, AppColors.cyan])),
            child: const Icon(Icons.shield_outlined, size: 18, color: AppColors.bg)),
          const SizedBox(width: 9),
          const Text('AURQYTH', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1)),
          const Text(' GUARD', style: TextStyle(color: AppColors.cyan, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
        ]),
        bottom: AppConfig.demoMode ? PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Container(
            width: double.infinity,
            color: AppColors.amber.withValues(alpha: .12),
            alignment: Alignment.center,
            child: const Text('DEMO MODE · LOCAL SAMPLE DATA · NO SERVER CONNECTION',
              style: TextStyle(color: AppColors.amber, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .8)),
          ),
        ) : null,
        actions: [
          if (allowed.contains('notifications')) IconButton(tooltip: 'Notifications', onPressed: () => context.push('/notifications'), icon: const Icon(Icons.notifications_none_rounded)),
          const SizedBox(width: 6),
        ],
      ),
      body: WorkModeGate(child: hasAccess ? child : const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('This workspace is not assigned to your employee account.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted))))),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? 0 : selected,
        onDestinationSelected: (i) => context.go(destinations[i].$1),
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.cyan.withValues(alpha: .14),
        destinations: destinations.map((d) => NavigationDestination(icon: Icon(d.$3), label: d.$2)).toList(),
      ),
    );
  }
}
