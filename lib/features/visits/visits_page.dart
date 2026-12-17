import 'package:material_ui/material_ui.dart';
import '../common/api_list_page.dart';
import '../../core/theme/app_theme.dart';
import 'visit_evidence_page.dart';
class VisitsPage extends StatelessWidget{
 const VisitsPage({super.key});
 @override Widget build(BuildContext context)=>DefaultTabController(length:4,child:Column(children:[
  const Padding(padding:EdgeInsets.fromLTRB(16,14,16,8),child:SectionTitle('Customer visits',subtitle:'Your planned visits, customer discovery, verification and evidence.')),
  const TabBar(isScrollable:true,tabAlignment:TabAlignment.start,labelColor:AppColors.cyan,unselectedLabelColor:AppColors.muted,indicatorColor:AppColors.cyan,tabs:[
   Tab(text:'Visits'),Tab(text:'Discovery'),Tab(text:'Verification'),Tab(text:'Evidence'),
  ]),
  const Expanded(child:TabBarView(children:[
   ApiListPage(title:'Assigned visits',subtitle:'Your planned and completed customer visits.',endpoint:'/visits/me',icon:Icons.location_on_outlined,emptyMessage:'No visits are assigned to you.'),
   ApiListPage(title:'Customer discovery',subtitle:'Customer discovery items available to you.',endpoint:'/mobile/customer-discovery',icon:Icons.person_search_outlined,emptyMessage:'No discovery items are available.'),
   ApiListPage(title:'Customer verification',subtitle:'Customer verification workflow records.',endpoint:'/mobile/customer-verifications',icon:Icons.verified_user_outlined,emptyMessage:'No verification records are available.'),
   VisitEvidencePage(),
  ])),
 ]));
}
