import 'package:material_ui/material_ui.dart';
import '../common/api_list_page.dart';
class RoutesPage extends StatelessWidget {
  const RoutesPage({super.key});
  @override
  Widget build(BuildContext context) => const ApiListPage(title: 'My routes & territories', subtitle: 'Assigned routes and territory coverage.', endpoint: '/routes', icon: Icons.route_outlined, emptyMessage: 'No routes have been assigned.');
}
