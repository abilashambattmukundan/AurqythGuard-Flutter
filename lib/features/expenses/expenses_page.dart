import 'package:material_ui/material_ui.dart';
import '../common/api_tabbed_page.dart';
class ExpensesPage extends StatelessWidget{
 const ExpensesPage({super.key});
 @override Widget build(BuildContext context)=>const ApiTabbedPage(
  title:'Expenses & reimbursements',subtitle:'Submit expense claims and review approved reimbursement records.',
  tabs:[
   ApiTabSpec(label:'Claims',title:'Expense claims',subtitle:'Your submitted expense claims and review status.',endpoint:'/expenses/me',icon:Icons.receipt_long_outlined,emptyMessage:'No expense claims found.'),
   ApiTabSpec(label:'Reimbursements',title:'Approved reimbursements',subtitle:'Approved expense claims eligible for reimbursement.',endpoint:'/reimbursements/me',icon:Icons.account_balance_wallet_outlined,emptyMessage:'No approved reimbursements found.'),
   ApiTabSpec(label:'Proof & receipts',title:'Expense evidence',subtitle:'Receipts and supporting evidence linked to your expense work.',endpoint:'/mobile/reimbursement-notes',icon:Icons.attach_file_outlined,emptyMessage:'No reimbursement evidence has been submitted.'),
  ],
 );
}