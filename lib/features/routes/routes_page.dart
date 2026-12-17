import 'package:material_ui/material_ui.dart';
import '../common/employee_workspace_page.dart';
class RoutesPage extends StatelessWidget{
 const RoutesPage({super.key});
 @override Widget build(BuildContext context)=>const EmployeeWorkspacePage(title:'My routes & territories',subtitle:'Submit and track route plans assigned to your employee workspace.',category:'route-plans',emptyMessage:'No route plans have been submitted.');
}