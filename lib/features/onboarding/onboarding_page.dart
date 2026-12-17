import 'package:material_ui/material_ui.dart';
import '../common/employee_workspace_page.dart';
class OnboardingPage extends StatelessWidget{
 const OnboardingPage({super.key});
 @override Widget build(BuildContext context)=>const EmployeeWorkspacePage(title:'Onboarding progress',subtitle:'Track joining actions, acknowledgements and checklist submissions.',category:'onboarding',emptyMessage:'No onboarding tasks are currently assigned.');
}