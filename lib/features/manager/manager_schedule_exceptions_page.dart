import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class ManagerScheduleExceptionsPage extends ConsumerStatefulWidget {
  const ManagerScheduleExceptionsPage({super.key});
  @override
  ConsumerState<ManagerScheduleExceptionsPage> createState() => _ManagerScheduleExceptionsPageState();
}

class _ManagerScheduleExceptionsPageState extends ConsumerState<ManagerScheduleExceptionsPage> {
  static const _types = <String, String>{
    'DayOff': 'Day off',
    'ShiftOverride': 'Shift override',
    'Unavailability': 'Unavailability',
  };
  late Future<List<Map<String, dynamic>>> _employeesFuture;
  late Future<List<Map<String, dynamic>>> _exceptionsFuture;
  String? _employeeId;
  String _type = 'DayOff';
  DateTime _date = DateTime.now();
  final _reason = TextEditingController();
  final _start = TextEditingController(text: '09:00');
  final _end = TextEditingController(text: '17:00');
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _employeesFuture = _employees();
    _exceptionsFuture = _exceptions();
  }

  Future<List<Map<String, dynamic>>> _employees() =>
      ref.read(apiRepositoryProvider).list('/employees', query: const {'page': 1, 'pageSize': 100});

  Future<List<Map<String, dynamic>>> _exceptions() =>
      ref.read(apiRepositoryProvider).list('/schedule-exceptions');

  Map<String, dynamic>? _byId(List<Map<String, dynamic>> rows, String id) {
    for (final row in rows) {
      if (fieldValue(row, ['id'], fallback: '') == id) return row;
    }
    return null;
  }

  void _message(String value) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  String _time(String value) {
    final match = RegExp(r'^([0-2][0-9]):([0-5][0-9])$').firstMatch(value.trim());
    if (match == null || int.parse(match.group(1)!) > 23) {
      throw const FormatException('Enter a valid 24-hour time, such as 09:00.');
    }
    return value.trim();
  }

  Future<void> _create(List<Map<String, dynamic>> employees) async {
    final employeeId = _employeeId;
    final employee = employeeId == null ? null : _byId(employees, employeeId);
    if (employee == null) {
      _message('Select an active employee in your permitted branch scope.');
      return;
    }
    final reason = _reason.text.trim();
    if (reason.isEmpty || reason.length > 1000) {
      _message('Enter a reason of 1–1000 characters.');
      return;
    }
    final branchId = fieldValue(employee, ['branchId'], fallback: '');
    if (branchId.isEmpty || branchId == '—') {
      _message('The employee branch is unavailable.');
      return;
    }
    String? startTime;
    String? endTime;
    if (_type == 'ShiftOverride') {
      try {
        startTime = _time(_start.text);
        endTime = _time(_end.text);
      } on FormatException catch (error) {
        _message(error.message);
        return;
      }
      if (endTime.compareTo(startTime) <= 0) {
        _message('Shift override end time must be after its start time.');
        return;
      }
    }
    setState(() => _saving = true);
    try {
      await ref.read(apiRepositoryProvider).post('/schedule-exceptions', data: {
        'branchId': branchId,
        'employeeId': employeeId,
        'date': '${_date.year.toString().padLeft(4, '0')}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
        'type': _type,
        'reason': reason,
        'startTime': startTime,
        'endTime': endTime,
      });
      if (!mounted) return;
      _reason.clear();
      setState(() => _exceptionsFuture = _exceptions());
      _message('Schedule exception created.');
    } catch (error) {
      _message('Could not create schedule exception: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
    children: [
      const SectionTitle('Schedule exceptions', subtitle: 'Record days off, shift overrides and employee unavailability within your permitted branches.'),
      const SizedBox(height: 12),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _employeesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const GlassCard(child: Center(child: CircularProgressIndicator()));
          if (snapshot.hasError) return GlassCard(child: Column(children: [
            Text('Employee directory unavailable: ${snapshot.error}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            TextButton(onPressed: () => setState(() => _employeesFuture = _employees()), child: const Text('Retry')),
          ]));
          final employees = (snapshot.data ?? []).where((e) => fieldValue(e, ['status'], fallback: 'Active').toLowerCase() == 'active').toList();
          final selectedId = employees.any((e) => fieldValue(e, ['id'], fallback: '') == _employeeId)
              ? _employeeId
              : (employees.isEmpty ? null : fieldValue(employees.first, ['id'], fallback: ''));
          if (_employeeId != selectedId) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _employeeId != selectedId) setState(() => _employeeId = selectedId);
            });
          }
          return GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Create exception', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            if (employees.isEmpty) const Text('No active employees are available in your branch scope.')
            else DropdownButtonFormField<String>(
              value: selectedId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Employee'),
              items: employees.map((e) {
                final id = fieldValue(e, ['id'], fallback: '');
                return DropdownMenuItem(value: id, child: Text('${fieldValue(e, ['firstName'])} ${fieldValue(e, ['lastName'])}', overflow: TextOverflow.ellipsis));
              }).toList(),
              onChanged: (value) => setState(() => _employeeId = value),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final selected = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (selected != null) setState(() => _date = selected);
              },
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Date: ${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}'),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(labelText: 'Exception type'),
              items: _types.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
              onChanged: (value) { if (value != null) setState(() => _type = value); },
            ),
            if (_type == 'ShiftOverride') ...[
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: _start, keyboardType: TextInputType.datetime, decoration: const InputDecoration(labelText: 'Start (HH:mm)'))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: _end, keyboardType: TextInputType.datetime, decoration: const InputDecoration(labelText: 'End (HH:mm)'))),
              ]),
            ],
            const SizedBox(height: 8),
            TextField(controller: _reason, minLines: 2, maxLines: 4, maxLength: 1000,
              decoration: const InputDecoration(labelText: 'Reason', alignLabelWithHint: true)),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: _saving || employees.isEmpty ? null : () => _create(employees),
              child: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Create exception'),
            )),
            const Text('Backend validates schedule.manage, employee status and branch access.',
              style: TextStyle(color: AppColors.muted, fontSize: 10)),
          ]));
        },
      ),
      const SizedBox(height: 16),
      Row(children: [
        const Expanded(child: SectionTitle('Existing exceptions')),
        IconButton(onPressed: () => setState(() => _exceptionsFuture = _exceptions()), icon: const Icon(Icons.refresh)),
      ]),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _exceptionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
          if (snapshot.hasError) return GlassCard(child: Column(children: [
            Text('Exceptions unavailable: ${snapshot.error}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            TextButton(onPressed: () => setState(() => _exceptionsFuture = _exceptions()), child: const Text('Retry')),
          ]));
          final rows = snapshot.data ?? [];
          if (rows.isEmpty) return const GlassCard(child: Text('No schedule exceptions found in your permitted branches.'));
          return Column(children: rows.map((row) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(fieldValue(row, ['employeeName']), style: const TextStyle(fontWeight: FontWeight.w700))),
                Text(fieldValue(row, ['type']), style: const TextStyle(color: AppColors.cyan, fontSize: 11)),
              ]),
              const SizedBox(height: 4),
              Text(fieldValue(row, ['date']), style: const TextStyle(fontSize: 12)),
              if (fieldValue(row, ['startTime'], fallback: '').isNotEmpty && fieldValue(row, ['startTime'], fallback: '') != '—')
                Text('${fieldValue(row, ['startTime'])} – ${fieldValue(row, ['endTime'])}', style: const TextStyle(fontSize: 12)),
              Text(fieldValue(row, ['reason']), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
              Text(fieldValue(row, ['branchName']), style: const TextStyle(color: AppColors.muted, fontSize: 10)),
            ])),
          )).toList());
        },
      ),
      const SizedBox(height: 8),
      const Text('The current backend contract supports listing and creating exceptions only. Editing, cancellation and approval require additional backend lifecycle endpoints.',
        style: TextStyle(color: AppColors.muted, fontSize: 10)),
    ],
  );
}
