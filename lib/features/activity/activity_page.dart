import 'package:material_ui/material_ui.dart';
import '../common/api_list_page.dart';
class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});
  @override
  Widget build(BuildContext context) => const ApiListPage(title: 'Field activity', subtitle: 'Your permitted work activity timeline.', endpoint: '/locations/activity', icon: Icons.timeline, emptyMessage: 'No activity summaries are available.');
}
