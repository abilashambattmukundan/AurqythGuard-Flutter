import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key});
  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}
class _TasksPageState extends ConsumerState<TasksPage> {
  late Future<List<Map<String, dynamic>>> _future;
  final Set<String> _busy = {};
  @override
  void initState() { super.initState(); _future = _load(); }
  Future<List<Map<String, dynamic>>> _load() => ref.read(apiRepositoryProvider).list('/tasks/me');
  Future<void> _change(Map<String, dynamic> task, String status) async {
    final id = fieldValue(task, ['id'], fallback: '');
    if (id.isEmpty || id == '—') return;
    setState(() => _busy.add(id));
    try {
      await ref.read(apiRepositoryProvider).dio.patch('/tasks/$id/status', data: {'status': status});
      setState(() => _future = _load());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Task update failed: $e')));
    } finally { if (mounted) setState(() => _busy.remove(id)); }
  }
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _future,
    builder: (context, s) => ListView(padding: const EdgeInsets.all(16), children: [
      const SectionTitle('My work', subtitle: 'Tasks assigned to your employee account.'),
      const SizedBox(height: 12),
      if (s.connectionState == ConnectionState.waiting) const Center(child: CircularProgressIndicator())
      else if (s.hasError) GlassCard(child: Text('Tasks could not be loaded: ${s.error}'))
      else if ((s.data ?? []).isEmpty) const GlassCard(child: Text('No tasks are assigned to you.', style: TextStyle(color: AppColors.muted)))
      else ...s.data!.map((t) {
        final id = fieldValue(t, ['id'], fallback: '');
        final status = fieldValue(t, ['status'], fallback: 'Pending');
        final busy = _busy.contains(id);
        return Padding(padding: const EdgeInsets.only(bottom: 10), child: GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(fieldValue(t, ['title','name']), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 6),
          Text(fieldValue(t, ['description'], fallback: 'No additional details.'), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 9),
          Row(children: [Expanded(child: Text('Due: ${fieldValue(t, ['dueAt'])}', style: const TextStyle(fontSize: 11, color: AppColors.muted))), Text(status, style: const TextStyle(color: AppColors.cyan, fontSize: 11))]),
          const SizedBox(height: 8),
          if (status.toLowerCase() != 'completed') Wrap(spacing: 8, children: [
            if (status.toLowerCase() == 'assigned')
              OutlinedButton(onPressed: busy ? null : () => _change(t, 'Accepted'), child: const Text('Accept task')),
            if (status.toLowerCase() == 'accepted')
              OutlinedButton(onPressed: busy ? null : () => _change(t, 'InProgress'), child: const Text('Start task')),
            ElevatedButton(onPressed: busy ? null : () => _change(t, 'Completed'), child: busy ? const SizedBox(width: 16,height:16,child:CircularProgressIndicator(strokeWidth:2)) : const Text('Complete')),
          ]),
        ])));
      }),
      const SizedBox(height: 8),
      const Text('Campaign assignments are not exposed by the current backend employee API.', style: TextStyle(color: AppColors.muted, fontSize: 11)),
    ]),
  );
}
