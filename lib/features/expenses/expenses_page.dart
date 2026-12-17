import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../common/api_list_page.dart';
import 'expense_claims_page.dart';
import 'expense_evidence_page.dart';

class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context) => const DefaultTabController(
    length: 3,
    child: const Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: SectionTitle(
            'Expenses & reimbursements',
            subtitle: 'Submit claims and review approved reimbursements.',
          ),
        ),
        TabBar(
          labelColor: AppColors.cyan,
          unselectedLabelColor: AppColors.muted,
          indicatorColor: AppColors.cyan,
          tabs: [
            Tab(text: 'Claims'),
            Tab(text: 'Reimbursements'),
            Tab(text: 'Evidence'),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              ExpenseClaimsPage(),
              ApiListPage(
                title: 'Approved reimbursements',
                subtitle: 'Approved expense claims eligible for reimbursement.',
                endpoint: '/reimbursements/me',
                icon: Icons.account_balance_wallet_outlined,
                emptyMessage: 'No approved reimbursements found.',
              ),
              ExpenseEvidencePage(),
            ],
          ),
        ),
      ],
    ),
  );
}
