import 'package:material_ui/material_ui.dart';
import '../common/api_tabbed_page.dart';
class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});
  @override
  Widget build(BuildContext context) => const ApiTabbedPage(
    title: 'Expenses & reimbursements',
    subtitle: 'Your claims, proof submissions and reimbursement status.',
    tabs: [
      ApiTabSpec(label: 'Expenses', title: 'My expense claims', subtitle: 'Expense records and claim status.', endpoint: '/expenses', icon: Icons.payments_outlined, emptyMessage: 'No expense claims found.'),
      ApiTabSpec(label: 'Reimbursements', title: 'Reimbursements', subtitle: 'Approved and processed reimbursements.', endpoint: '/expenses/reimbursements', icon: Icons.account_balance_wallet_outlined, emptyMessage: 'No reimbursements found.'),
    ],
  );
}
