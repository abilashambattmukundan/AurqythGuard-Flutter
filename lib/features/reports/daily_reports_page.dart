import 'package:flutter/material.dart';
import '../common/api_list_page.dart';
class DailyReportsPage extends StatelessWidget {
  const DailyReportsPage({super.key});
  @override
  Widget build(BuildContext context) => const ApiListPage(title: 'Daily work reports', subtitle: 'Attendance, field visits, task completion and daily submissions.', endpoint: '/reports/daily', icon: Icons.assessment_outlined, emptyMessage: 'No daily reports are available.');
}
