import 'package:flutter/material.dart';
import '../common/api_list_page.dart';
class LeavePage extends StatelessWidget {
  const LeavePage({super.key});
  @override
  Widget build(BuildContext context) => const ApiListPage(
    title: 'Leave & breaks',
    subtitle: 'Your leave records, approved breaks and attendance exceptions.',
    endpoint: '/attendance/leave',
    icon: Icons.event_available_outlined,
    emptyMessage: 'No leave or break records found.',
  );
}
