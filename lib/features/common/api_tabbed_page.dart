import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import 'api_list_page.dart';

class ApiTabSpec {
  const ApiTabSpec({required this.label, required this.title, required this.subtitle, required this.endpoint, required this.icon, required this.emptyMessage});
  final String label, title, subtitle, endpoint, emptyMessage;
  final IconData icon;
}

class ApiTabbedPage extends StatelessWidget {
  const ApiTabbedPage({super.key, required this.title, required this.subtitle, required this.tabs});
  final String title, subtitle;
  final List<ApiTabSpec> tabs;
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: tabs.length,
    child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 8), child: SectionTitle(title, subtitle: subtitle)),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelColor: AppColors.cyan,
        unselectedLabelColor: AppColors.muted,
        indicatorColor: AppColors.cyan,
        tabs: tabs.map((tab) => Tab(text: tab.label)).toList(),
      )),
      Expanded(child: TabBarView(children: tabs.map((tab) => ApiListPage(
        title: tab.title,
        subtitle: tab.subtitle,
        endpoint: tab.endpoint,
        icon: tab.icon,
        emptyMessage: tab.emptyMessage,
      )).toList())),
    ]),
  );
}
