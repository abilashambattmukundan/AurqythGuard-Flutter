import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class SchedulesPage extends ConsumerStatefulWidget {
  const SchedulesPage({super.key});
  @override
  ConsumerState<SchedulesPage> createState() => _SchedulesPageState();
}
class _SchedulesPageState extends ConsumerState<SchedulesPage> {
  late Future<List<Map<String, dynamic>>> _future;
  @override
  void initState() { super.initState(); _future = ref.read(apiRepositoryProvider).list('/schedules'); }
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _future, builder: (context, s) => ListView(padding: const EdgeInsets.all(16), children: [
      const SectionTitle('My schedule', subtitle: 'Published shifts, working hours and assigned breaks.'),
      const SizedBox(height: 14),
      if (s.connectionState == ConnectionState.waiting) const Center(child: CircularProgressIndicator())
      else if (s.hasError) const GlassCard(child: Text('Your schedule is unavailable.'))
      else if ((s.data ?? []).isEmpty) const GlassCard(child: Text('No published shifts are available.', style: TextStyle(color: AppColors.muted)))
      else ...s.data!.map((r) => Padding(padding: const EdgeInsets.only(bottom: 10), child: GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(fieldValue(r, ['shiftName','name','title']), style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.calendar_today_outlined, size: 15, color: AppColors.cyan), const SizedBox(width: 7),
          Expanded(child: Text(fieldValue(r, ['date','workDate','effectiveDate']))),
          const Icon(Icons.schedule, size: 15, color: AppColors.cyan), const SizedBox(width: 7),
          Text('${fieldValue(r, ['startTime','startsAt'])} – ${fieldValue(r, ['endTime','endsAt'])}'),
        ]),
        const SizedBox(height: 7),
        Text('Break: ${fieldValue(r, ['breakDuration','breakMinutes'], fallback: 'Not specified')}', style: const TextStyle(color: AppColors.muted, fontSize: 11)),
        const SizedBox(height: 4),
        Text(fieldValue(r, ['status','publicationStatus']), style: const TextStyle(color: AppColors.cyan, fontSize: 10)),
      ])))),
    ]),
  );
}
