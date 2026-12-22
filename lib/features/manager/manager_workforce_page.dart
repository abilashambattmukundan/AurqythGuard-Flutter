import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

/// Manager/HR review queues. Each list and decision is tenant- and
/// branch-scoped by the API; this page never treats local role metadata as
/// authorization.
class ManagerWorkforcePage extends StatelessWidget {
  const ManagerWorkforcePage({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Column(children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: SectionTitle('Workforce review', subtitle: 'Attendance corrections and employee leave requests.'),
      ),
      const SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TabBar(
          tabs: const [
            Tab(text: 'Attendance'),
            Tab(text: 'Leave'),
          ],
          labelColor: AppColors.cyan,
          unselectedLabelColor: AppColors.muted,
          indicatorColor: AppColors.cyan,
        ),
      ),
      const Expanded(child: TabBarView(children: [
        _ManagerReviewQueue(
          endpoint: '/attendance/corrections',
          title: 'Attendance corrections',
          emptyText: 'No attendance correction requests.',
          subtitleKeys: ['employeeName'],
          detailKeys: ['reason'],
          dateKeys: ['proposedTime', 'submittedAt'],
          statusKeys: ['status'],
          pendingStates: ['pending', 'pendingreview'],
        ),
        _ManagerReviewQueue(
          endpoint: '/leave',
          title: 'Leave requests',
          emptyText: 'No leave requests.',
          subtitleKeys: ['employeeName'],
          detailKeys: ['leaveType', 'reason'],
          dateKeys: ['startDate', 'endDate'],
          statusKeys: ['status'],
          pendingStates: ['pending'],
        ),
      ])),
    ]),
  );
}

class _ManagerReviewQueue extends ConsumerStatefulWidget {
  const _ManagerReviewQueue({
    required this.endpoint,
    required this.title,
    required this.emptyText,
    required this.subtitleKeys,
    required this.detailKeys,
    required this.dateKeys,
    required this.statusKeys,
    required this.pendingStates,
  });

  final String endpoint;
  final String title;
  final String emptyText;
  final List<String> subtitleKeys;
  final List<String> detailKeys;
  final List<String> dateKeys;
  final List<String> statusKeys;
  final List<String> pendingStates;

  @override
  ConsumerState<_ManagerReviewQueue> createState() => _ManagerReviewQueueState();
}

class _ManagerReviewQueueState extends ConsumerState<_ManagerReviewQueue> {
  late Future<List<Map<String, dynamic>>> _future;
  final Set<String> _busy = <String>{};
  final Map<String, String> _notes = <String, String>{};

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() =>
      ref.read(apiRepositoryProvider).list(widget.endpoint);

  Future<void> _review(Map<String, dynamic> item, bool approve) async {
    final id = fieldValue(item, ['id'], fallback: '');
    if (id == '—' || id.isEmpty || _busy.contains(id)) return;
    setState(() => _busy.add(id));
    try {
      await ref.read(apiRepositoryProvider).post(
        widget.endpoint == '/leave'
            ? '/leave/$id/review'
            : '/attendance/corrections/$id/review',
        data: {
          'approve': approve,
          'note': (_notes[id]?.trim().isNotEmpty ?? false) ? _notes[id]!.trim() : null,
        },
      );
      if (!mounted) return;
      setState(() => _future = _load());
      _notify(approve ? 'Request approved.' : 'Request rejected.');
    } catch (error) {
      _notify('Review failed: $error');
    } finally {
      if (mounted) setState(() => _busy.remove(id));
    }
  }

  void _notify(String value) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _future,
    builder: (context, snapshot) => RefreshIndicator(
      onRefresh: () async => setState(() => _future = _load()),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          if (snapshot.connectionState == ConnectionState.waiting)
            const Center(child: Padding(
              padding: EdgeInsets.all(28),
              child: CircularProgressIndicator(),
            ))
          else if (snapshot.hasError)
            GlassCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lock_outline, color: AppColors.amber),
                const SizedBox(height: 8),
                Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text(
                  'This queue requires the matching backend review permission and branch access. The server remains the authorization boundary.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text('${snapshot.error}', style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => setState(() => _future = _load()),
                    child: const Text('Retry'),
                  ),
                ),
              ],
            ))
          else if ((snapshot.data ?? []).isEmpty)
            GlassCard(child: Center(child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(widget.emptyText, style: const TextStyle(color: AppColors.muted)),
            )))
          else
            ...snapshot.data!.map((item) {
              final id = fieldValue(item, ['id'], fallback: '');
              final status = fieldValue(item, widget.statusKeys, fallback: 'Unknown');
              final pending = widget.pendingStates.contains(status.toLowerCase().replaceAll('_', ''));
              final busy = _busy.contains(id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text(
                        fieldValue(item, widget.subtitleKeys, fallback: 'Employee request'),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                      )),
                      Text(status, style: const TextStyle(
                        color: AppColors.cyan,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      )),
                    ]),
                    const SizedBox(height: 6),
                    for (final key in widget.detailKeys)
                      if (fieldValue(item, [key], fallback: '').trim().isNotEmpty &&
                          fieldValue(item, [key], fallback: '') != '—')
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text(
                            '${key == 'leaveType' ? 'Type' : key == 'reason' ? 'Reason' : key}: ${fieldValue(item, [key])}',
                            style: const TextStyle(color: AppColors.muted, fontSize: 12),
                          ),
                        ),
                    if (widget.endpoint == '/leave') ...[
                      Text('From: ${fieldValue(item, ['startDate'])}',
                        style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                      Text('To: ${fieldValue(item, ['endDate'])}',
                        style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                    ] else
                      Text('Proposed time: ${fieldValue(item, ['proposedTime'])}',
                        style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                    if (pending) ...[
                      const SizedBox(height: 10),
                      TextField(
                        minLines: 1,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Decision note (optional)'),
                        onChanged: (value) => _notes[id] = value,
                      ),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: OutlinedButton(
                          onPressed: busy ? null : () => _review(item, false),
                          child: const Text('Reject'),
                        )),
                        const SizedBox(width: 8),
                        Expanded(child: ElevatedButton(
                          onPressed: busy ? null : () => _review(item, true),
                          child: busy
                              ? const SizedBox(width: 16, height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Approve'),
                        )),
                      ]),
                    ] else if (fieldValue(item, ['reviewNote'], fallback: '').trim().isNotEmpty)
                      Text('Review note: ${fieldValue(item, ['reviewNote'])}',
                        style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                  ],
                )),
              );
            }),
        ],
      ),
    ),
  );
}
