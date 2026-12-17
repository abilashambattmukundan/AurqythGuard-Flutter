import 'package:material_ui/material_ui.dart';
import '../common/api_tabbed_page.dart';
class DailyReportsPage extends StatelessWidget {
 const DailyReportsPage({super.key});
 @override Widget build(BuildContext context)=>const ApiTabbedPage(
  title:'Performance & reports',subtitle:'Your daily field reports and submitted summaries.',
  tabs:[
   ApiTabSpec(label:'Daily reports',title:'My daily reports',subtitle:'Reports submitted from your mobile workspace.',endpoint:'/mobile/daily-reports',icon:Icons.assessment_outlined,emptyMessage:'No daily reports have been submitted.'),
   ApiTabSpec(label:'Activity',title:'Activity timeline',subtitle:'Your recorded operational activity.',endpoint:'/mobile/activity',icon:Icons.timeline,emptyMessage:'No activity is available.'),
  ],
 );
}