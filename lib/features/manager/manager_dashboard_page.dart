import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class ManagerDashboardPage extends ConsumerStatefulWidget {
  const ManagerDashboardPage({super.key});
  @override
  ConsumerState<ManagerDashboardPage> createState() => _ManagerDashboardPageState();
}

class _ManagerDashboardPageState extends ConsumerState<ManagerDashboardPage> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(apiRepositoryProvider).get('/dashboard/overview');
  }

  List<Map<String, dynamic>> _maps(Object? value) {
    if (value is! List) return [];
    return value.whereType<Map>().map((x) => Map<String, dynamic>.from(x)).toList();
  }

  Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return ListView(padding: const EdgeInsets.all(16), children: [
          const SectionTitle('Manager dashboard', subtitle: 'Branch-scoped workforce and operational overview.'),
          const SizedBox(height: 12),
          GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.lock_outline, color: AppColors.amber),
            const SizedBox(height: 8),
            const Text('Dashboard unavailable', style: TextStyle(fontWeight: FontWeight.w800)),
            const Text('The API applies tenant and branch scope and may restrict team metrics to users with employee.read.',
              style: TextStyle(color: AppColors.muted, fontSize: 12)),
            const SizedBox(height: 5),
            Text('${snapshot.error}', style: const TextStyle(color: AppColors.muted, fontSize: 11)),
            Align(alignment: Alignment.centerRight, child: TextButton(
              onPressed: () => setState(() => _future = ref.read(apiRepositoryProvider).get('/dashboard/overview')),
              child: const Text('Retry'),
            )),
          ])),
        ]);
      }
      final data = snapshot.data ?? {};
      final metrics = _maps(data['metrics']);
      final pulse = _map(data['teamPulse']);
      final trend = _maps(data['trend']);
      final attention = _map(data['attention']);
      return RefreshIndicator(
        onRefresh: () async => setState(() => _future = ref.read(apiRepositoryProvider).get('/dashboard/overview')),
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 28), children: [
          const SectionTitle('Manager dashboard', subtitle: 'Current workforce status and items requiring attention.'),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: metrics.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.65,
            ),
            itemBuilder: (context, index) {
              final metric = metrics[index];
              return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(fieldValue(metric, ['label']), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                const SizedBox(height: 5),
                Text(fieldValue(metric, ['value'], fallback: '0'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                Text(fieldValue(metric, ['change']), maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 9)),
              ]));
            },
          ),
          const SizedBox(height: 14),
          const SectionTitle('Team pulse'),
          const SizedBox(height: 8),
          GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(fieldValue(pulse, ['statusLabel'], fallback: 'Workforce status'), style: const TextStyle(fontWeight: FontWeight.w800))),
              Text('${fieldValue(pulse, ['score'], fallback: '0')}%', style: const TextStyle(color: AppColors.cyan, fontSize: 20, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(
              value: (double.tryParse(fieldValue(pulse, ['score'], fallback: '0')) ?? 0).clamp(0, 100) / 100,
              minHeight: 8,
              backgroundColor: AppColors.muted.withValues(alpha: 0.18),
            )),
            const SizedBox(height: 8),
            Text('${fieldValue(pulse, ['onDuty'], fallback: '0')} on duty of ${fieldValue(pulse, ['totalEmployees'], fallback: '0')} active employees',
              style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            Text(fieldValue(pulse, ['description']), style: const TextStyle(color: AppColors.muted, fontSize: 10)),
          ])),
          const SizedBox(height: 14),
          const SectionTitle('Visit activity · last 7 days'),
          const SizedBox(height: 8),
          GlassCard(child: trend.isEmpty
              ? const Text('No trend data available.', style: TextStyle(color: AppColors.muted))
              : Column(children: trend.map((day) {
                  final count = int.tryParse(fieldValue(day, ['visits'], fallback: '0')) ?? 0;
                  final max = trend.map((x) => int.tryParse(fieldValue(x, ['visits'], fallback: '0')) ?? 0).fold<int>(1, (a, b) => a > b ? a : b);
                  return Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [
                    SizedBox(width: 42, child: Text(fieldValue(day, ['day']), style: const TextStyle(color: AppColors.muted, fontSize: 11))),
                    Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(99), child: LinearProgressIndicator(
                      value: count / max, minHeight: 7, backgroundColor: AppColors.muted.withValues(alpha: 0.15),
                    ))),
                    const SizedBox(width: 8),
                    SizedBox(width: 22, child: Text('$count', textAlign: TextAlign.end, style: const TextStyle(fontSize: 11))),
                  ]));
                }).toList())),
          const SizedBox(height: 14),
          const SectionTitle('Pending attention'),
          const SizedBox(height: 8),
          GlassCard(child: Row(children: [
            const Icon(Icons.pending_actions_outlined, color: AppColors.amber),
            const SizedBox(width: 10),
            Expanded(child: Text('${fieldValue(attention, ['count'], fallback: '0')} leave and attendance items awaiting review',
              style: const TextStyle(fontWeight: FontWeight.w700))),
          ])),
        ]),
      );
    },
  );
}
