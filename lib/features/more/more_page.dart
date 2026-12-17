import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
class MorePage extends StatelessWidget {
  const MorePage({super.key});
  static const items = [
    ('Requests','/requests',Icons.calendar_month_outlined),
    ('Payslips','/payslips',Icons.receipt_long_outlined),
    ('Documents','/documents',Icons.description_outlined),
    ('Expenses','/expenses',Icons.payments_outlined),
    ('Daily reports','/daily-reports',Icons.assessment_outlined),
    ('Routes','/routes',Icons.route_outlined),
    ('Activity','/activity',Icons.timeline),
    ('Onboarding','/onboarding',Icons.fact_check_outlined),
    ('Privacy & data','/privacy',Icons.shield_outlined),
    ('My schedule','/schedules',Icons.schedule_outlined),
    ('Leave & breaks','/leave',Icons.event_available_outlined),
    ('Support','/support',Icons.support_agent),
    ('Notifications','/notifications',Icons.notifications_none),
  ];
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('YOUR WORKSPACE', style: TextStyle(color: AppColors.cyan, fontSize: 10, letterSpacing: 1.6, fontWeight: FontWeight.w800)),
    const SizedBox(height: 8), const Text('More services', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
    const SizedBox(height: 6), const Text('Employee tools and self-service features.', style: TextStyle(color: AppColors.muted)),
    const SizedBox(height: 16),
    GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.28),
      itemCount: items.length, itemBuilder: (context, i) {
        final item = items[i];
        return InkWell(onTap: () => context.push(item.$2), borderRadius: BorderRadius.circular(16),
          child: GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(item.$3, color: AppColors.cyan, size: 25), const Spacer(),
            Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 3), const Text('Open workspace', style: TextStyle(color: AppColors.muted, fontSize: 10)),
          ])));
      }),
  ]);
}
