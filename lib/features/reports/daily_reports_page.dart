import 'package:material_ui/material_ui.dart';
import '../common/employee_workspace_page.dart';
class DailyReportsPage extends StatelessWidget{
 const DailyReportsPage({super.key});
 @override Widget build(BuildContext context)=>const EmployeeWorkspacePage(title:'Daily work reports',subtitle:'Submit your daily work summary and review previous submissions.',category:'daily-reports',emptyMessage:'No daily reports have been submitted.');
}