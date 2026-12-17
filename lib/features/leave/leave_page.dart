import 'package:material_ui/material_ui.dart';
import '../common/api_tabbed_page.dart';
class LeavePage extends StatelessWidget {
  const LeavePage({super.key});
  @override
  Widget build(BuildContext context) => const ApiTabbedPage(
    title: 'Attendance & leave',
    subtitle: 'Leave records, schedule exceptions and attendance corrections.',
    tabs: [
      ApiTabSpec(label: 'Leave', title: 'Leave & breaks', subtitle: 'Your leave records and approved break windows.', endpoint: '/attendance/leave', icon: Icons.event_available_outlined, emptyMessage: 'No leave or break records found.'),
      ApiTabSpec(label: 'Schedule', title: 'Schedule exceptions', subtitle: 'Changes and exceptions to your published schedule.', endpoint: '/schedules/exceptions', icon: Icons.schedule_outlined, emptyMessage: 'No schedule exceptions found.'),
      ApiTabSpec(label: 'Attendance', title: 'Attendance exceptions', subtitle: 'Attendance records requiring attention.', endpoint: '/attendance/exceptions', icon: Icons.warning_amber_outlined, emptyMessage: 'No attendance exceptions found.'),
      ApiTabSpec(label: 'Corrections', title: 'Attendance corrections', subtitle: 'Your attendance correction requests and status.', endpoint: '/attendance/corrections', icon: Icons.edit_calendar_outlined, emptyMessage: 'No correction records found.'),
    ],
  );
}
