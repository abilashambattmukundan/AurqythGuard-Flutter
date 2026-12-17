import 'package:flutter/material.dart';
import '../common/api_list_page.dart';
class TasksPage extends StatelessWidget {
  const TasksPage({super.key});
  @override
  Widget build(BuildContext context) => const ApiListPage(
    title: 'My tasks',
    subtitle: 'Assignments, follow-ups and campaign activities.',
    endpoint: '/tasks',
    icon: Icons.check_circle_outline,
    emptyMessage: 'You have no assigned tasks.',
  );
}
