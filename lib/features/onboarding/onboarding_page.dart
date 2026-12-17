import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}
class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  late Future<Map<String, dynamic>> _future;
  @override
  void initState() { super.initState(); _future = ref.read(apiRepositoryProvider).get('/hr/onboarding'); }
  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _future, builder: (context, s) => ListView(padding: const EdgeInsets.all(16), children: [
      const Text('EMPLOYEE JOURNEY', style: TextStyle(color: AppColors.cyan, letterSpacing: 1.5, fontSize: 10, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8), const Text('Onboarding progress', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6), const Text('Track your joining checklist and required documents.', style: TextStyle(color: AppColors.muted)),
      const SizedBox(height: 16),
      if (s.connectionState == ConnectionState.waiting) const Center(child: CircularProgressIndicator())
      else if (s.hasError) const GlassCard(child: Text('Onboarding information is unavailable.'))
      else ...s.data!.entries.map((e) => Padding(padding: const EdgeInsets.only(bottom: 8), child: GlassCard(child: Row(children: [
        const Icon(Icons.task_alt, color: AppColors.cyan), const SizedBox(width: 12),
        Expanded(child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600))),
        Flexible(child: Text(e.value.toString(), style: const TextStyle(color: AppColors.muted), textAlign: TextAlign.end)),
      ])))),
    ]),
  );
}
