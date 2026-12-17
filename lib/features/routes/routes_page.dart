import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../common/employee_workspace_page.dart';

class RoutesPage extends StatelessWidget {
  const RoutesPage({super.key});

  @override
  Widget build(BuildContext context) => const DefaultTabController(
    length: 3,
    child: const Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: SectionTitle(
            'Routes & territories',
            subtitle: 'Submit route plans, territory records and customer discovery notes.',
          ),
        ),
        TabBar(
          labelColor: AppColors.cyan,
          unselectedLabelColor: AppColors.muted,
          indicatorColor: AppColors.cyan,
          tabs: [
            Tab(text: 'Route plans'),
            Tab(text: 'Territories'),
            Tab(text: 'Discovery'),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              EmployeeWorkspacePage(
                title: 'My route plans',
                subtitle: 'Create and track route plans.',
                category: 'route-plans',
                emptyMessage: 'No route plans have been submitted.',
              ),
              EmployeeWorkspacePage(
                title: 'Territory assignments',
                subtitle: 'Submit territory updates and assignment notes.',
                category: 'territory-assignments',
                emptyMessage: 'No territory records found.',
              ),
              EmployeeWorkspacePage(
                title: 'Customer discovery',
                subtitle: 'Record new customer discovery and prospect notes.',
                category: 'customer-discovery',
                emptyMessage: 'No discovery records found.',
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
