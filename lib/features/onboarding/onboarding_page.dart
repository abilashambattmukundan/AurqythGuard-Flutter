import 'package:material_ui/material_ui.dart';
import '../common/api_list_page.dart';
class OnboardingPage extends StatelessWidget {
 const OnboardingPage({super.key});
 @override Widget build(BuildContext context)=>const ApiListPage(
  title:'Onboarding progress',subtitle:'Your joining checklist, assigned actions and document acknowledgements.',
  endpoint:'/mobile/onboarding',icon:Icons.task_alt,emptyMessage:'No onboarding tasks are currently assigned.');
}