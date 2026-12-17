import 'package:material_ui/material_ui.dart';
import '../common/api_list_page.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import 'visit_evidence_page.dart';
import 'customer_verification_page.dart';
import 'crm_leads_page.dart';
import 'employee_visits_page.dart';
class VisitsPage extends StatelessWidget{
 const VisitsPage({super.key});
 @override Widget build(BuildContext context)=>DefaultTabController(length:5,child:Column(children:[
  const Padding(padding:const EdgeInsets.fromLTRB(16,14,16,8),child:const SectionTitle('Customer visits',subtitle:'Your planned visits, customer discovery, verification and evidence.')),
  const TabBar(isScrollable:true,tabAlignment:TabAlignment.start,labelColor:AppColors.cyan,unselectedLabelColor:AppColors.muted,indicatorColor:AppColors.cyan,tabs:[
   Tab(text:'Visits'),Tab(text:'Leads'),Tab(text:'Discovery'),Tab(text:'Verification'),Tab(text:'Evidence'),
  ]),
  const Expanded(child:TabBarView(children:[
   EmployeeVisitsPage(),
   CrmLeadsPage(),
   ApiListPage(title:'Customer discovery',subtitle:'Customer discovery items available to you.',endpoint:'/mobile/customer-discovery',icon:Icons.person_search_outlined,emptyMessage:'No discovery items are available.'),
   CustomerVerificationPage(),
   VisitEvidencePage(),
  ])),
 ]));
}
