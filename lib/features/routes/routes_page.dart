import 'package:material_ui/material_ui.dart';
import '../common/api_tabbed_page.dart';
class RoutesPage extends StatelessWidget {
 const RoutesPage({super.key});
 @override Widget build(BuildContext context)=>const ApiTabbedPage(
  title:'My routes & territories',subtitle:'Assigned route plans, territories and customer discovery.',
  tabs:[
   ApiTabSpec(label:'Routes',title:'My route plans',subtitle:'Route plans assigned to your employee account.',endpoint:'/mobile/route-plans',icon:Icons.route_outlined,emptyMessage:'No route plans are assigned.'),
   ApiTabSpec(label:'Territories',title:'Territory assignments',subtitle:'Your territory coverage and ownership.',endpoint:'/mobile/territory-assignments',icon:Icons.map_outlined,emptyMessage:'No territory assignments found.'),
   ApiTabSpec(label:'Customers',title:'Customer discovery',subtitle:'Customer discovery records available to you.',endpoint:'/mobile/customer-discovery',icon:Icons.person_search_outlined,emptyMessage:'No discovery records found.'),
  ],
 );
}