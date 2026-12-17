import 'package:material_ui/material_ui.dart';
import '../common/api_tabbed_page.dart';
class TasksPage extends StatelessWidget {
  const TasksPage({super.key});
  @override
  Widget build(BuildContext context) => const ApiTabbedPage(
    title: 'My work',
    subtitle: 'Assigned tasks and active campaigns.',
    tabs: [
      ApiTabSpec(label: 'Tasks', title: 'Assigned tasks', subtitle: 'Tasks and campaigns assigned to your account.', endpoint: '/tasks', icon: Icons.check_circle_outline, emptyMessage: 'You have no assigned tasks.'),
      ApiTabSpec(label: 'Campaigns', title: 'Campaigns', subtitle: 'Campaign activity available to your employee account.', endpoint: '/campaigns', icon: Icons.campaign_outlined, emptyMessage: 'No campaigns are assigned to you.'),
    ],
  );
}
