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
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(apiRepositoryProvider).get('/schedules/me');
  }

  List<Map<String, dynamic>> _rows(Object? value) {
    if (value is! List) return [];
    return value
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _future,
    builder: (context, snapshot) {
      final schedules = _rows(snapshot.data?['schedules']);
      final exceptions = _rows(snapshot.data?['exceptions']);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionTitle(
            'My schedule',
            subtitle: 'Your assigned working hours and schedule exceptions.',
          ),
          const SizedBox(height: 14),
          if (snapshot.connectionState == ConnectionState.waiting)
            const Center(child: CircularProgressIndicator())
          else if (snapshot.hasError)
            GlassCard(child: Text('Schedule unavailable: ${snapshot.error}'))
          else ...[
            const SectionTitle('Weekly working hours'),
            const SizedBox(height: 8),
            if (schedules.isEmpty)
              const GlassCard(
                child: Text(
                  'No weekly schedule has been published.',
                  style: TextStyle(color: AppColors.muted),
                ),
              )
            else
              ...schedules.map((row) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          fieldValue(row, ['dayOfWeek']),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        '${fieldValue(row, ['startTime'])} – ${fieldValue(row, ['endTime'])}',
                        style: const TextStyle(color: AppColors.cyan),
                      ),
                    ],
                  ),
                ),
              )),
            const SizedBox(height: 16),
            const SectionTitle('Schedule exceptions'),
            const SizedBox(height: 8),
            if (exceptions.isEmpty)
              const GlassCard(
                child: Text(
                  'No schedule exceptions.',
                  style: TextStyle(color: AppColors.muted),
                ),
              )
            else
              ...exceptions.map((row) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(fieldValue(row, ['type'])),
                    subtitle: Text(
                      '${fieldValue(row, ['date'])} · ${fieldValue(row, ['reason'])}',
                    ),
                  ),
                ),
              )),
          ],
        ],
      );
    },
  );
}
