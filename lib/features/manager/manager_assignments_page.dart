import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class ManagerAssignmentsPage extends ConsumerStatefulWidget {
  const ManagerAssignmentsPage({super.key});
  @override
  ConsumerState<ManagerAssignmentsPage> createState() => _ManagerAssignmentsPageState();
}

class _ManagerAssignmentsPageState extends ConsumerState<ManagerAssignmentsPage> {
  static const categories = <String, String>{
    'route-plans': 'Route plans',
    'territory-assignments': 'Territory assignments',
    'campaigns': 'Campaigns',
    'onboarding': 'Onboarding',
    'reimbursement-notes': 'Reimbursement notes',
    'daily-reports': 'Daily reports',
    'activity': 'Activity',
    'customer-discovery': 'Customer discovery',
  };

  late Future<List<Map<String, dynamic>>> _employeesFuture;
  late Future<List<Map<String, dynamic>>> _itemsFuture;
  final _title = TextEditingController();
  final _description = TextEditingController();
  String? _employeeId;
  String _category = 'route-plans';
  bool _saving = false;
  final Set<String> _busy = <String>{};

  @override
  void initState() {
    super.initState();
    _employeesFuture = _loadEmployees();
    _itemsFuture = _loadItems();
  }

  Future<List<Map<String, dynamic>>> _loadEmployees() =>
      ref.read(apiRepositoryProvider).list('/employees', query: const {'page': 1, 'pageSize': 100});

  Future<List<Map<String, dynamic>>> _loadItems() {
    final employeeId = _employeeId;
    return ref.read(apiRepositoryProvider).list(
      '/mobile/admin/$_category',
      query: employeeId == null ? null : {'employeeId': employeeId},
    );
  }

  void _refresh() => setState(() {
    _employeesFuture = _loadEmployees();
    _itemsFuture = _loadItems();
  });

  void _notify(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _assign() async {
    if (_employeeId == null) {
      _notify('Select an employee first.');
      return;
    }
    if (_title.text.trim().isEmpty) {
      _notify('Enter an assignment title.');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(apiRepositoryProvider).post('/mobile/admin', data: {
        'employeeId': _employeeId,
        'category': _category,
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'payload': {'source': 'manager-mobile'},
      });
      _title.clear();
      _description.clear();
      if (!mounted) return;
      setState(() => _itemsFuture = _loadItems());
      _notify('Assignment created.');
    } catch (error) {
      _notify('Assignment failed: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _transition(Map<String, dynamic> item, String status) async {
    final id = fieldValue(item, ['id'], fallback: '');
    if (id.isEmpty || id == '—' || _busy.contains(id)) return;
    setState(() => _busy.add(id));
    try {
      await ref.read(apiRepositoryProvider).dio.patch(
        '/mobile/admin/$_category/$id',
        data: {'status': status},
      );
      if (!mounted) return;
      setState(() => _itemsFuture = _loadItems());
      _notify('Assignment moved to $status.');
    } catch (error) {
      _notify('Status update failed: $error');
    } finally {
      if (mounted) setState(() => _busy.remove(id));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
    children: [
      const SectionTitle(
        'Work assignments',
        subtitle: 'Assign field and employee workflows, then track their progress.',
      ),
      const SizedBox(height: 12),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _employeesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const GlassCard(child: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) {
            return GlassCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Employee directory unavailable', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('${snapshot.error}', style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                TextButton(onPressed: () => setState(() => _employeesFuture = _loadEmployees()), child: const Text('Retry')),
              ],
            ));
          }
          final employees = snapshot.data ?? [];
          if (employees.isEmpty) {
            return const GlassCard(child: Text('No active employees are available in your permitted branch scope.'));
          }
          final selected = employees.any((e) => fieldValue(e, ['id'], fallback: '') == _employeeId)
              ? _employeeId
              : fieldValue(employees.first, ['id'], fallback: '');
          if (_employeeId != selected) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _employeeId != selected) {
                setState(() {
                _employeeId = selected;
                _itemsFuture = _loadItems();
                });
              }
            });
          }
          return GlassCard(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Create assignment', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: selected?.isEmpty == true ? null : selected,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Employee'),
                items: employees.map((e) {
                  final id = fieldValue(e, ['id'], fallback: '');
                  final name = '${fieldValue(e, ['firstName'])} ${fieldValue(e, ['lastName'])}';
                  final code = fieldValue(e, ['employeeCode'], fallback: '');
                  return DropdownMenuItem(value: id, child: Text('$name · $code', overflow: TextOverflow.ellipsis));
                }).toList(),
                onChanged: (value) => setState(() {
                  _employeeId = value;
                  _itemsFuture = _loadItems();
                }),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Assignment type'),
                items: categories.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                onChanged: (value) => setState(() {
                  if (value == null) return;
                  _category = value;
                  _itemsFuture = _loadItems();
                }),
              ),
              const SizedBox(height: 8),
              TextField(controller: _title, maxLength: 180, decoration: const InputDecoration(labelText: 'Assignment title')),
              const SizedBox(height: 8),
              TextField(controller: _description, minLines: 2, maxLines: 3, maxLength: 4000,
                decoration: const InputDecoration(labelText: 'Instructions')),
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, child: ElevatedButton(
                onPressed: _saving ? null : _assign,
                child: _saving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Assign to employee'),
              )),
            ],
          ));
        },
      ),
      const SizedBox(height: 16),
      Row(children: [
        const Expanded(child: SectionTitle('Assignment queue')),
        IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh)),
      ]),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _itemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) {
            return GlassCard(child: Column(children: [
              Text('Queue unavailable: ${snapshot.error}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              TextButton(onPressed: () => setState(() => _itemsFuture = _loadItems()), child: const Text('Retry')),
            ]));
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const GlassCard(child: Text('No assignments in this category for the selected employee.',
              style: TextStyle(color: AppColors.muted)));
          }
          return Column(children: items.map((item) {
            final id = fieldValue(item, ['id'], fallback: '');
            final status = fieldValue(item, ['status'], fallback: 'Unknown');
            final state = status.toLowerCase();
            final busy = _busy.contains(id);
            final next = switch (state) {
              'assigned' => 'Acknowledged',
              'submitted' => 'Acknowledged',
              'acknowledged' => 'InProgress',
              'inprogress' => 'Completed',
              _ => null,
            };
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(fieldValue(item, ['title']), style: const TextStyle(fontWeight: FontWeight.w700))),
                    Text(status, style: const TextStyle(color: AppColors.cyan, fontSize: 11)),
                  ]),
                  const SizedBox(height: 5),
                  Text(fieldValue(item, ['description'], fallback: 'No instructions supplied.'),
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  if (next != null) ...[
                    const SizedBox(height: 8),
                    Align(alignment: Alignment.centerRight, child: OutlinedButton(
                      onPressed: busy ? null : () => _transition(item, next),
                      child: Text(busy ? 'Updating…' : 'Move to $next'),
                    )),
                  ],
                ],
              )),
            );
          }).toList());
        },
      ),
    ],
  );
}
