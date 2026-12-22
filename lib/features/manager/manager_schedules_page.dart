import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class ManagerSchedulesPage extends ConsumerStatefulWidget {
  const ManagerSchedulesPage({super.key});
  @override
  ConsumerState<ManagerSchedulesPage> createState() => _ManagerSchedulesPageState();
}

class _ManagerSchedulesPageState extends ConsumerState<ManagerSchedulesPage> {
  static const _days = <String>['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  late Future<List<Map<String, dynamic>>> _employeesFuture;
  late Future<List<Map<String, dynamic>>> _branchesFuture;
  late Future<List<Map<String, dynamic>>> _schedulesFuture;
  String? _employeeId;
  int _day = 1;
  final _start = TextEditingController(text: '09:00');
  final _end = TextEditingController(text: '17:00');
  bool _crossesMidnight = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _employeesFuture = _load('/employees');
    _branchesFuture = _load('/branches');
    _schedulesFuture = _load('/schedules');
  }

  Future<List<Map<String, dynamic>>> _load(String path) =>
      ref.read(apiRepositoryProvider).list(path, query: path == '/employees'
          ? const {'page': 1, 'pageSize': 100}
          : null);

  void _refresh() => setState(() {
    _employeesFuture = _load('/employees');
    _branchesFuture = _load('/branches');
    _schedulesFuture = _load('/schedules');
  });

  void _message(String value) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Map<String, dynamic>? _byId(List<Map<String, dynamic>> rows, String id) {
    for (final row in rows) {
      if (fieldValue(row, ['id'], fallback: '') == id) return row;
    }
    return null;
  }

  String _time(String value) {
    final match = RegExp(r'^([0-2][0-9]):([0-5][0-9])$').firstMatch(value.trim());
    if (match == null || int.parse(match.group(1)!) > 23) {
      throw const FormatException('Use 24-hour HH:mm time, for example 09:00.');
    }
    return '${value.trim()}:00';
  }

  Future<void> _create(List<Map<String, dynamic>> employees, List<Map<String, dynamic>> branches) async {
    final employeeId = _employeeId;
    if (employeeId == null) {
      _message('Select an employee first.');
      return;
    }
    final employee = _byId(employees, employeeId);
    if (employee == null) {
      _message('Selected employee is no longer available. Refresh and try again.');
      return;
    }
    final branchId = fieldValue(employee, ['branchId'], fallback: '');
    final branch = _byId(branches, branchId);
    if (branch == null) {
      _message('The employee branch or its time zone is unavailable.');
      return;
    }
    final timeZone = fieldValue(branch, ['timeZoneId'], fallback: '');
    if (timeZone.isEmpty) {
      _message('The employee branch has no configured time zone.');
      return;
    }
    String start, end;
    try {
      start = _time(_start.text);
      end = _time(_end.text);
    } on FormatException catch (error) {
      _message(error.message);
      return;
    }
    if (start == end) {
      _message('Start and end times must be different.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(apiRepositoryProvider).post('/schedules', data: {
        'branchId': branchId,
        'employeeId': employeeId,
        'dayOfWeek': _day,
        'startTime': start,
        'endTime': end,
        'timeZoneId': timeZone,
        'crossesMidnight': _crossesMidnight,
      });
      if (!mounted) return;
      setState(() => _schedulesFuture = _load('/schedules'));
      _message('Weekly schedule created for ${fieldValue(employee, ['firstName'])} ${fieldValue(employee, ['lastName'])}.');
    } catch (error) {
      _message('Schedule creation failed: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
    children: [
      const SectionTitle('Manager schedules', subtitle: 'Create weekly employee schedules and review schedules within your permitted branches.'),
      const SizedBox(height: 12),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _employeesFuture,
        builder: (context, employeeSnapshot) => FutureBuilder<List<Map<String, dynamic>>>(
          future: _branchesFuture,
          builder: (context, branchSnapshot) {
            if (employeeSnapshot.connectionState == ConnectionState.waiting || branchSnapshot.connectionState == ConnectionState.waiting) {
              return const GlassCard(child: Center(child: CircularProgressIndicator()));
            }
            if (employeeSnapshot.hasError || branchSnapshot.hasError) {
              return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Employee or branch directory unavailable', style: TextStyle(fontWeight: FontWeight.w700)),
                Text('${employeeSnapshot.error ?? branchSnapshot.error}', style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                TextButton(onPressed: () { setState(() { _employeesFuture = _load('/employees'); _branchesFuture = _load('/branches'); }); }, child: const Text('Retry')),
              ]));
            }
            final employees = employeeSnapshot.data ?? [];
            final branches = branchSnapshot.data ?? [];
            final active = employees.where((e) => fieldValue(e, ['status'], fallback: 'Active').toLowerCase() == 'active').toList();
            final selectedId = active.any((e) => fieldValue(e, ['id'], fallback: '') == _employeeId)
                ? _employeeId
                : (active.isEmpty ? null : fieldValue(active.first, ['id'], fallback: ''));
            if (_employeeId != selectedId) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _employeeId != selectedId) setState(() => _employeeId = selectedId);
              });
            }
            return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Create weekly schedule', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (active.isEmpty) const Text('No active employees are available in your branch scope.')
              else DropdownButtonFormField<String>(
                initialValue: selectedId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Employee'),
                items: active.map((e) {
                  final id = fieldValue(e, ['id'], fallback: '');
                  return DropdownMenuItem(value: id, child: Text('${fieldValue(e, ['firstName'])} ${fieldValue(e, ['lastName'])} · ${fieldValue(e, ['employeeCode'])}', overflow: TextOverflow.ellipsis));
                }).toList(),
                onChanged: (value) => setState(() => _employeeId = value),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: _day,
                decoration: const InputDecoration(labelText: 'Day of week'),
                items: List.generate(7, (i) => DropdownMenuItem(value: i, child: Text(_days[i]))),
                onChanged: (value) { if (value != null) setState(() => _day = value); },
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: _start, keyboardType: TextInputType.datetime, decoration: const InputDecoration(labelText: 'Start (HH:mm)'))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: _end, keyboardType: TextInputType.datetime, decoration: const InputDecoration(labelText: 'End (HH:mm)'))),
              ]),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _crossesMidnight,
                onChanged: (value) => setState(() => _crossesMidnight = value ?? false),
                title: const Text('Shift crosses midnight'),
                dense: true,
              ),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: ElevatedButton(
                onPressed: _saving || active.isEmpty ? null : () => _create(active, branches),
                child: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Publish schedule'),
              )),
              const SizedBox(height: 4),
              const Text('The branch time zone is used. The backend enforces schedule.manage and branch access.',
                style: TextStyle(color: AppColors.muted, fontSize: 10)),
            ]));
          },
        ),
      ),
      const SizedBox(height: 16),
      Row(children: [
        const Expanded(child: SectionTitle('Branch schedule overview')),
        IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
      ]),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _schedulesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
          if (snapshot.hasError) {
            return GlassCard(child: Column(children: [
            Text('Schedules unavailable: ${snapshot.error}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            TextButton(onPressed: () => setState(() => _schedulesFuture = _load('/schedules')), child: const Text('Retry')),
          ]));
          }
          final rows = snapshot.data ?? [];
          if (rows.isEmpty) return const GlassCard(child: Text('No weekly schedules found in your permitted branches.'));
          return Column(children: rows.map((row) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(fieldValue(row, ['employeeName']), style: const TextStyle(fontWeight: FontWeight.w700))),
                Text(fieldValue(row, ['dayOfWeek']), style: const TextStyle(color: AppColors.cyan, fontSize: 11)),
              ]),
              const SizedBox(height: 4),
              Text('${fieldValue(row, ['startTime'])} – ${fieldValue(row, ['endTime'])}${fieldValue(row, ['crossesMidnight'], fallback: 'false') == 'true' ? ' · overnight' : ''}',
                style: const TextStyle(fontSize: 13)),
              Text('${fieldValue(row, ['branchName'])} · ${fieldValue(row, ['timeZoneId'])}',
                style: const TextStyle(color: AppColors.muted, fontSize: 11)),
            ])),
          )).toList());
        },
      ),
    ],
  );
}
