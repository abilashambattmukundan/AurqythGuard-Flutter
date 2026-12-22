import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/network/employee_navigation.dart';

class MorePage extends ConsumerWidget {
  const MorePage({super.key});
  static const items = [
    ('Requests','/requests',Icons.calendar_month_outlined,'my-requests'),
    ('Manager approvals','/manager-approvals',Icons.approval_outlined,'manager-approvals'),
    ('Workforce review','/manager-workforce',Icons.fact_check_outlined,'manager-workforce'),
    ('Work assignments','/manager-assignments',Icons.assignment_ind_outlined,'manager-assignments'),
    ('Schedule management','/manager-schedules',Icons.calendar_month_outlined,'manager-schedules'),
    ('Schedule exceptions','/manager-schedule-exceptions',Icons.event_busy_outlined,'manager-schedule-exceptions'),
    ('Manager dashboard','/manager-dashboard',Icons.dashboard_outlined,'manager-dashboard'),
    ('Payslips','/payslips',Icons.receipt_long_outlined,'my-payslips'),
    ('Documents','/documents',Icons.description_outlined,'my-documents'),
    ('Expenses','/expenses',Icons.payments_outlined,'expenses'),
    ('Daily reports','/daily-reports',Icons.assessment_outlined,'daily-reports'),
    ('Routes','/routes',Icons.route_outlined,'routes'),
    ('Activity','/activity',Icons.timeline,'activity'),
    ('Onboarding','/onboarding',Icons.fact_check_outlined,'employee-onboarding'),
    ('Privacy & data','/privacy',Icons.shield_outlined,'privacy'),
    ('My schedule','/schedules',Icons.schedule_outlined,'schedules'),
    ('Leave & breaks','/leave',Icons.event_available_outlined,'leave'),
    ('Support','/support',Icons.support_agent,'tickets'),
    ('Notifications','/notifications',Icons.notifications_none,'notifications'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = ref.watch(employeeModuleIdsProvider).valueOrNull ?? fieldEmployeeFallbackModules;
    final visibleItems = items.where((item) => item.$4 == 'manager-approvals' || item.$4 == 'manager-workforce' || item.$4 == 'manager-assignments' || item.$4 == 'manager-schedules' || item.$4 == 'manager-dashboard' || item.$4 == 'manager-schedule-exceptions' || allowed.contains(item.$4)).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('YOUR WORKSPACE', style: TextStyle(color: AppColors.cyan, fontSize: 10, letterSpacing: 1.6, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      const Text('More services', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      const Text('Employee tools and self-service features.', style: TextStyle(color: AppColors.muted)),
      const SizedBox(height: 16),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.28),
        itemCount: visibleItems.length,
        itemBuilder: (context, i) {
          final item = visibleItems[i];
          return InkWell(
            onTap: () => context.push(item.$2),
            borderRadius: BorderRadius.circular(16),
            child: GlassCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.$3, color: AppColors.cyan, size: 25),
                const Spacer(),
                Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                const Text('Open workspace', style: TextStyle(color: AppColors.muted, fontSize: 10)),
              ],
            )),
          );
        },
      ),
    ]);
  }
}
