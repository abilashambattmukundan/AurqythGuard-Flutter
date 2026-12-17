import 'package:material_ui/material_ui.dart';
import '../common/api_list_page.dart';
import '../../core/theme/app_theme.dart';
import 'expense_claims_page.dart';
import 'expense_claims_page.dart';
class ExpensesPage extends StatelessWidget{
 const ExpensesPage({super.key});
 @override Widget build(BuildContext context)=>DefaultTabController(length:3,child:Column(children:[
  const Padding(padding:EdgeInsets.fromLTRB(16,14,16,8),child:SectionTitle('Expenses & reimbursements',subtitle:'Submit claims and review approved reimbursements.')),
  const TabBar(labelColor:AppColors.cyan,unselectedLabelColor:AppColors.muted,indicatorColor:AppColors.cyan,tabs:[Tab(text:'Claims'),Tab(text:'Reimbursements'),Tab(text:'Evidence')]),
  const Expanded(child:TabBarView(children:[
   ExpenseClaimsPage(),
   ApiListPage(title:'Approved reimbursements',subtitle:'Approved expense claims eligible for reimbursement.',endpoint:'/reimbursements/me',icon:Icons.account_balance_wallet_outlined,emptyMessage:'No approved reimbursements found.'),
   ApiListPage(title:'Expense evidence',subtitle:'Receipts and supporting evidence linked to your expense work.',endpoint:'/mobile/reimbursement-notes',icon:Icons.attach_file_outlined,emptyMessage:'No reimbursement evidence has been submitted.'),
  ])),
 ]));
}
