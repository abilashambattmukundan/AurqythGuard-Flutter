import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class VisitsPage extends ConsumerStatefulWidget {
  const VisitsPage({super.key});
  @override
  ConsumerState<VisitsPage> createState() => _VisitsPageState();
}
class _VisitsPageState extends ConsumerState<VisitsPage> {
  late Future<List<Map<String, dynamic>>> _future;
  final Set<String> _busy = {};
  @override
  void initState() { super.initState(); _future = _load(); }
  Future<List<Map<String, dynamic>>> _load() => ref.read(apiRepositoryProvider).list('/visits/me');
  Future<void> _transition(Map<String, dynamic> visit, String action) async {
    final id = fieldValue(visit, ['id'], fallback: '');
    if (id.isEmpty || id == '—') return;
    setState(() => _busy.add(id));
    try {
      await ref.read(apiRepositoryProvider).dio.patch('/visits/$id', data: {'action': action});
      setState(() => _future = _load());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Visit update failed: $e')));
    } finally { if (mounted) setState(() => _busy.remove(id)); }
  }
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _future,
    builder: (context, s) => ListView(padding: const EdgeInsets.all(16), children: [
      const SectionTitle('Customer visits', subtitle: 'Your assigned visits and visit lifecycle.'),
      const SizedBox(height: 12),
      if (s.connectionState == ConnectionState.waiting) const Center(child: CircularProgressIndicator())
      else if (s.hasError) GlassCard(child: Text('Visits could not be loaded: ${s.error}'))
      else if ((s.data ?? []).isEmpty) const GlassCard(child: Text('No visits are assigned to you.', style: TextStyle(color: AppColors.muted)))
      else ...s.data!.map((v) {
        final id = fieldValue(v, ['id'], fallback: '');
        final state = fieldValue(v, ['state','status'], fallback: 'Planned');
        final normalized = state.toLowerCase();
        final busy = _busy.contains(id);
        return Padding(padding: const EdgeInsets.only(bottom: 10), child: GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(fieldValue(v, ['title','name']), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 7),
          Text('Planned: ${fieldValue(v, ['plannedAt'])}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 7),
          Text(state, style: const TextStyle(color: AppColors.cyan, fontSize: 11)),
          const SizedBox(height: 8),
          if (normalized != 'completed') ElevatedButton(
            onPressed: busy ? null : () => _transition(v, normalized == 'planned' || normalized == 'scheduled' ? 'start' : 'complete'),
            child: busy ? const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2)) : Text(normalized == 'planned' || normalized == 'scheduled' ? 'Start visit' : 'Complete visit'),
          ),
        ])));
      }),
      const SizedBox(height: 8),
      const Text('Customer discovery, OTP/QR confirmation and evidence upload are not currently exposed by the backend API.', style: TextStyle(color: AppColors.muted, fontSize: 11)),
    ]),
  );
}
