import 'package:material_ui/material_ui.dart';
import '../common/api_list_page.dart';
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context) => const ApiListPage(
    title: 'Notifications',
    subtitle: 'Operational alerts, approvals and company announcements.',
    endpoint: '/notifications',
    icon: Icons.notifications_none,
    emptyMessage: 'You are all caught up.',
  );
}
