import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class RequestsPage extends ConsumerStatefulWidget {
  const RequestsPage({super.key});
  @override
  ConsumerState<RequestsPage> createState() => _RequestsPageState();
}
class _RequestsPageState extends ConsumerState<RequestsPage> {
  String _type = 'leave';
  final _reason = TextEditingController(), _from = TextEditingController(), _to = TextEditingController(), _amount = TextEditingController(), _startTime = TextEditingController(), _endTime = TextEditingController();
  PlatformFile? _proof;
  bool _sending = false;
  List<Map<String, dynamic>> _history = [];
  bool _loading = true;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    setState(() => _loading = true);
    try { _history = await ref.read(apiRepositoryProvider).list('/hr/requests/me', query: {'type': _type}); }
    catch (_) { _history = []; }
    if (mounted) setState(() => _loading = false);
  }
  Future<void> _submit() async {
    if (_reason.text.trim().isEmpty) { _message('Enter a reason for this request.'); return; }
    if (_type == 'leave' && (_from.text.isEmpty || _to.text.isEmpty)) { _message('Select the leave start and end dates.'); return; }
    if (_type == 'permission' && (_startTime.text.isEmpty || _endTime.text.isEmpty)) { _message('Select the permission start and end times.'); return; }
    if (_type == 'claim' && (_proof == null || _proof!.path == null)) { _message('Attach a readable proof file for your expense claim.'); return; }
    if (_type == 'claim' && (double.tryParse(_amount.text) ?? 0) <= 0) { _message('Enter a valid claim amount.'); return; }
    setState(() => _sending = true);
    try {
      final dio = ref.read(apiRepositoryProvider).dio;
      if (_type == 'claim') {
        final form = FormData.fromMap({
          'type': _type, 'reason': _reason.text.trim(), 'amount': _amount.text,
          'proof': await MultipartFile.fromFile(_proof!.path!, filename: _proof!.name),
        });
        await dio.post('/hr/requests/me', data: form);
      } else if (_type == 'permission') {
        await dio.post('/hr/requests/me', data: {'type': _type, 'reason': _reason.text.trim(), 'startTime': _startTime.text, 'endTime': _endTime.text});
      } else {
        await dio.post('/hr/requests/me', data: {'type': _type, 'reason': _reason.text.trim(), 'fromDate': _from.text, 'toDate': _to.text});
      }
      _reason.clear(); _from.clear(); _to.clear(); _amount.clear(); _startTime.clear(); _endTime.clear(); _proof = null;
      await _load(); _message('Your request was submitted.');
    } on DioException { _message('Request could not be submitted. Please check your details and retry.'); }
    finally { if (mounted) setState(() => _sending = false); }
  }
  void _message(String text) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text))); }
  @override
  void dispose() { _reason.dispose(); _from.dispose(); _to.dispose(); _amount.dispose(); _startTime.dispose(); _endTime.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const SectionTitle('My requests', subtitle: 'Leave, permission, resignation and expense claims.'),
    const SizedBox(height: 16),
    GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('New request', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
      const SizedBox(height: 13),
      DropdownButtonFormField<String>(key: ValueKey(_type), initialValue: _type, decoration: const InputDecoration(labelText: 'Request type'),
        items: const [
          DropdownMenuItem(value: 'leave', child: Text('Leave')),
          DropdownMenuItem(value: 'permission', child: Text('Permission')),
          DropdownMenuItem(value: 'resignation', child: Text('Resignation')),
          DropdownMenuItem(value: 'claim', child: Text('Expense claim')),
        ], onChanged: (v) { if (v != null) setState(() { _type = v; _load(); }); }),
      if (_type == 'permission') ...[\n        const SizedBox(height: 12),\n        TextField(controller: _startTime, readOnly: true, decoration: const InputDecoration(labelText: 'Permission start time', suffixIcon: Icon(Icons.schedule)),\n          onTap: () async { final t = await showTimePicker(context: context, initialTime: TimeOfDay.now()); if (t != null) _startTime.text = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}'; }),\n        const SizedBox(height: 12),\n        TextField(controller: _endTime, readOnly: true, decoration: const InputDecoration(labelText: 'Permission end time', suffixIcon: Icon(Icons.schedule)),\n          onTap: () async { final t = await showTimePicker(context: context, initialTime: TimeOfDay.now()); if (t != null) _endTime.text = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}'; }),\n      ] else if (_type != 'resignation') ...[
        const SizedBox(height: 12),
        TextField(controller: _from, readOnly: true, decoration: const InputDecoration(labelText: 'From date / start', suffixIcon: Icon(Icons.calendar_today)),
          onTap: () async { final d = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2100), initialDate: DateTime.now()); if (d != null) _from.text = d.toIso8601String().substring(0, 10); }),
        const SizedBox(height: 12),
        TextField(controller: _to, readOnly: true, decoration: const InputDecoration(labelText: 'To date / end', suffixIcon: Icon(Icons.calendar_today)),
          onTap: () async { final d = await showDatePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime(2100), initialDate: DateTime.now()); if (d != null) _to.text = d.toIso8601String().substring(0, 10); }),
      ],
      if (_type == 'claim') ...[
        const SizedBox(height: 12), TextField(controller: _amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Claim amount')),
        const SizedBox(height: 12), OutlinedButton.icon(onPressed: () async { final f = await FilePicker.platform.pickFiles(withData: false, type: FileType.custom, allowedExtensions: ['pdf','jpg','jpeg','png']); if (f != null) setState(() => _proof = f.files.single); }, icon: const Icon(Icons.attach_file), label: Text(_proof?.name ?? 'Attach proof (PDF or image)')),
      ],
      const SizedBox(height: 12),
      TextField(controller: _reason, minLines: 3, maxLines: 5, decoration: const InputDecoration(labelText: 'Reason / details', alignLabelWithHint: true)),
      const SizedBox(height: 14),
      SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _sending ? null : _submit, child: _sending ? const CircularProgressIndicator() : const Text('Submit request'))),
    ])),
    const SizedBox(height: 18),
    const SectionTitle('Request history'),
    const SizedBox(height: 10),
    if (_loading) const Center(child: CircularProgressIndicator())
    else if (_history.isEmpty) const GlassCard(child: Text('No requests found for this category.', style: TextStyle(color: AppColors.muted)))
    else ..._history.map((r) => Padding(padding: const EdgeInsets.only(bottom: 9), child: GlassCard(child: ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(fieldValue(r, ['type','requestType','reason'])),
      subtitle: Text(fieldValue(r, ['fromDate','submittedAt','createdAt'])),
      trailing: Text(fieldValue(r, ['status','approvalStatus']), style: const TextStyle(color: AppColors.cyan, fontSize: 11)),
    )))),
  ]);
}
