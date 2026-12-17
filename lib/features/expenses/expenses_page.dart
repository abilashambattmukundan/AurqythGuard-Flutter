import 'package:flutter/material.dart';
import '../common/api_list_page.dart';
class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});
  @override
  Widget build(BuildContext context) => const ApiListPage(title: 'Expenses & reimbursements', subtitle: 'Your submitted claims and reimbursement status.', endpoint: '/expenses', icon: Icons.payments_outlined, emptyMessage: 'No expense claims found.');
}
