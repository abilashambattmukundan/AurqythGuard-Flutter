import 'package:material_ui/material_ui.dart';
import '../common/api_tabbed_page.dart';
class VisitsPage extends StatelessWidget {
 const VisitsPage({super.key});
 @override Widget build(BuildContext context)=>const ApiTabbedPage(
  title:'Customer visits',subtitle:'Your planned visits, discovery and visit evidence.',
  tabs:[
   ApiTabSpec(label:'Visits',title:'Assigned visits',subtitle:'Your planned and completed customer visits.',endpoint:'/visits/me',icon:Icons.location_on_outlined,emptyMessage:'No visits are assigned to you.'),
   ApiTabSpec(label:'Discovery',title:'Customer discovery',subtitle:'Customer discovery items in your permitted scope.',endpoint:'/mobile/customer-discovery',icon:Icons.person_search_outlined,emptyMessage:'No discovery items are available.'),
   ApiTabSpec(label:'Verification',title:'Customer verification',subtitle:'OTP and QR verification records linked to your work.',endpoint:'/mobile/customer-verifications',icon:Icons.verified_user_outlined,emptyMessage:'No verification records are available.'),
   ApiTabSpec(label:'Evidence',title:'Visit evidence',subtitle:'Evidence records submitted for your visits.',endpoint:'/mobile/visit-evidence',icon:Icons.fact_check_outlined,emptyMessage:'No visit evidence has been submitted.'),
  ],
 );
}