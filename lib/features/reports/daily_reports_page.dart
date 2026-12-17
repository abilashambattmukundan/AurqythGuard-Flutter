import 'package:material_ui/material_ui.dart';
import '../common/api_tabbed_page.dart';
class DailyReportsPage extends StatelessWidget {
  const DailyReportsPage({super.key});
  @override
  Widget build(BuildContext context) => const ApiTabbedPage(
    title: 'Performance & reports',
    subtitle: 'Daily work reporting and productivity information.',
    tabs: [
      ApiTabSpec(label: 'Daily reports', title: 'Daily work reports', subtitle: 'Attendance, visits and task summaries.', endpoint: '/reports/daily', icon: Icons.assessment_outlined, emptyMessage: 'No daily reports are available.'),
      ApiTabSpec(label: 'Productivity', title: 'Productivity', subtitle: 'Your permission-scoped productivity indicators.', endpoint: '/analytics/productivity', icon: Icons.trending_up, emptyMessage: 'No productivity information is available.'),
      ApiTabSpec(label: 'Performance', title: 'Performance', subtitle: 'Employee performance indicators and feedback.', endpoint: '/hr/analytics/performance', icon: Icons.insights_outlined, emptyMessage: 'No performance indicators are available.'),
    ],
  );
}
