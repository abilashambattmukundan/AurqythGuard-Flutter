import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_state.dart';
import '../../core/widgets/glass_card.dart';

class ApiListPage extends ConsumerStatefulWidget {
  const ApiListPage({super.key, required this.title, required this.subtitle, required this.endpoint, required this.icon, this.emptyMessage = 'Nothing to display yet.'});
  final String title, subtitle, endpoint, emptyMessage;
  final IconData icon;
  @override
  ConsumerState<ApiListPage> createState() => _ApiListPageState();
}
class _ApiListPageState extends ConsumerState<ApiListPage> {
  late Future<List<Map<String, dynamic>>> _future;
  @override
  void initState() { super.initState(); _load(); }
  void _load() => _future = ref.read(apiRepositoryProvider).list(widget.endpoint);
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _future,
    builder: (context, snapshot) => AsyncStateView(
      loading: snapshot.connectionState == ConnectionState.waiting,
      error: snapshot.error,
      onRetry: () => setState(_load),
      child: RefreshIndicator(
        onRefresh: () async => setState(_load),
        color: AppColors.cyan,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            SectionTitle(widget.title, subtitle: widget.subtitle),
            const SizedBox(height: 18),
            if ((snapshot.data ?? []).isEmpty)
              GlassCard(child: Column(children: [
                Icon(widget.icon, color: AppColors.muted, size: 32),
                const SizedBox(height: 10), Text(widget.emptyMessage, style: const TextStyle(color: AppColors.muted)),
              ]))
            else ...(snapshot.data ?? []).map((row) {
              final title = fieldValue(row, ['title', 'name', 'subject', 'customerName', 'businessName', 'taskName', 'id']);
              final subtitle = fieldValue(row, ['description', 'address', 'scheduledAt', 'date', 'category', 'type']);
              final status = fieldValue(row, ['status', 'state', 'approvalStatus']);
              return Padding(padding: const EdgeInsets.only(bottom: 10), child: GlassCard(child: Row(children: [
                Container(width: 38, height: 38, decoration: BoxDecoration(color: AppColors.cyan.withValues(alpha: .1), borderRadius: BorderRadius.circular(11)), child: Icon(widget.icon, color: AppColors.cyan, size: 19)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  const SizedBox(height: 5), Text(status, style: const TextStyle(color: AppColors.cyan, fontSize: 10)),
                ])),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ])));
            }),
          ],
        ),
      ),
    ),
  );
}
