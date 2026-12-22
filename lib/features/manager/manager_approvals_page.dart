import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

/// Manager-facing approval inbox. The backend's request.manage policy is the
/// authorization boundary; employees without the permission receive a 403.
class ManagerApprovalsPage extends ConsumerStatefulWidget {
  const ManagerApprovalsPage({super.key});
  @override
  ConsumerState<ManagerApprovalsPage> createState() => _ManagerApprovalsPageState();
}

class _ManagerApprovalsPageState extends ConsumerState<ManagerApprovalsPage> {
  late Future<List<Map<String, dynamic>>> _future;
  final Set<String> _busy = <String>{};
  final Map<String, String> _notes = <String, String>{};
  @override
  void initState() { super.initState(); _future = _load(); }
  Future<List<Map<String, dynamic>>> _load() =>
      ref.read(apiRepositoryProvider).list('/requests', query: const {'page': 1, 'pageSize': 100});

  Future<void> _resolve(Map<String, dynamic> item, bool approve) async {
    final id = fieldValue(item, ['id'], fallback: '');
    if (id.isEmpty || id == '—' || _busy.contains(id)) return;
    setState(() => _busy.add(id));
    try {
      await ref.read(apiRepositoryProvider).post('/requests/$id/resolve', data: {
        'approve': approve,
        'note': (_notes[id]?.trim().isNotEmpty ?? false) ? _notes[id]!.trim() : null,
      });
      if (!mounted) return;
      setState(() => _future = _load());
      _message(approve ? 'Request approved.' : 'Request rejected.');
    } catch (error) {
      _message('Could not resolve request: $error');
    } finally {
      if (mounted) setState(() => _busy.remove(id));
    }
  }

  void _message(String value) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _future,
    builder: (context, snapshot) => RefreshIndicator(
      onRefresh: () async => setState(() => _future = _load()),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          const SectionTitle('Manager approvals', subtitle: 'Review employee requests and record an auditable decision.'),
          const SizedBox(height: 14),
          if (snapshot.connectionState == ConnectionState.waiting)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
          else if (snapshot.hasError)
            GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.lock_outline, color: AppColors.amber),
              const SizedBox(height: 8),
              const Text('Approval inbox unavailable', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Text('This workspace requires the backend request.manage permission. If your role should have access, ask an administrator to review your role and branch scope.\n\n${snapshot.error}',
                style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: () => setState(() => _future = _load()), child: const Text('Retry')),
            ]))
          else if ((snapshot.data ?? []).isEmpty)
            const GlassCard(child: Center(child: Padding(padding: EdgeInsets.all(18),
              child: Text('No employee requests require review.', style: TextStyle(color: AppColors.muted)))))
          else
            ...snapshot.data!.map((item) {
              final id = fieldValue(item, ['id'], fallback: '');
              final status = fieldValue(item, ['status', 'state'], fallback: 'Pending');
              final pending = ['pending', 'submitted'].contains(status.toLowerCase());
              final busy = _busy.contains(id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(fieldValue(item, ['category'], fallback: 'Employee request'),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                    Text(status, style: const TextStyle(color: AppColors.cyan, fontSize: 11, fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 7),
                  Text(fieldValue(item, ['description']), style: const TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 6),
                  Text('Employee: ${fieldValue(item, ['employeeName', 'employeeId'])}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                  if (pending) ...[
                    const SizedBox(height: 10),
                    TextField(key: ValueKey('approval-note-$id'), minLines: 1, maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Decision note (optional)'),
                      onChanged: (value) => _notes[id] = value),
                    const SizedBox(height: 9),
                    Row(children: [
                      Expanded(child: OutlinedButton(onPressed: busy ? null : () => _resolve(item, false), child: const Text('Reject'))),
                      const SizedBox(width: 8),
                      Expanded(child: ElevatedButton(onPressed: busy ? null : () => _resolve(item, true),
                        child: busy ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Approve'))),
                    ]),
                  ] else if (fieldValue(item, ['resolutionNote'], fallback: '').trim().isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Text('Decision note: ${fieldValue(item, ['resolutionNote'])}',
                      style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                  ],
                ])),
              );
            }),
        ],
      ),
    ),
  );
}
