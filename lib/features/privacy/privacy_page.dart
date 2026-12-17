import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class PrivacyPage extends ConsumerStatefulWidget {
  const PrivacyPage({super.key});
  @override
  ConsumerState<PrivacyPage> createState() => _PrivacyPageState();
}
class _PrivacyPageState extends ConsumerState<PrivacyPage> {
  late Future<Map<String, dynamic>> _future;
  @override
  void initState() { super.initState(); _future = ref.read(apiRepositoryProvider).get('/privacy'); }
  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _future,
    builder: (context, s) => ListView(padding: const EdgeInsets.all(16), children: [
      const SectionTitle('Privacy & data', subtitle: 'Understand how your organisation governs employee information.'),
      const SizedBox(height: 14),
      if (s.connectionState == ConnectionState.waiting) const Center(child: CircularProgressIndicator())
      else if (s.hasError) const GlassCard(child: Text('Privacy settings are currently unavailable.'))
      else ...s.data!.entries.map((e) => Padding(padding: const EdgeInsets.only(bottom: 9), child: GlassCard(child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_outlined, color: AppColors.cyan, size: 19),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.key, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5), Text(e.value.toString(), style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4)),
          ])),
        ],
      )))),
      const SizedBox(height: 8),
      const Text('Location is requested for explicit work actions and is governed by your organisation’s disclosed schedule. Contact your administrator to exercise applicable privacy rights.', style: TextStyle(color: AppColors.muted, fontSize: 11, height: 1.5)),
    ]),
  );
}
