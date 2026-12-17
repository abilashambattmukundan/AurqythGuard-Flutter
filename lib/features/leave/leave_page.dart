import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class LeavePage extends ConsumerStatefulWidget {
  const LeavePage({super.key});
  @override
  ConsumerState<LeavePage> createState() => _LeavePageState();
}
class _LeavePageState extends ConsumerState<LeavePage> {
  late Future<List<Map<String, dynamic>>> _leave;
  late Future<List<Map<String, dynamic>>> _corrections;
  final _reason = TextEditingController();
  final _start = TextEditingController();
  final _end = TextEditingController();
  String _leaveType = 'Annual';
  bool _sending = false;
  @override
  void initState() { super.initState(); _reload(); }
  void _reload() {
    _leave = ref.read(apiRepositoryProvider).list('/leave/me');
    _corrections = ref.read(apiRepositoryProvider).list('/attendance/corrections/me');
  }
  Future<void> _date(TextEditingController c) async {
    final d = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 730)), initialDate: DateTime.now());
    if (d != null) setState(() => c.text = d.toIso8601String().substring(0,10));
  }
  Future<void> _submit() async {
    if (_start.text.isEmpty || _end.text.isEmpty || _reason.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choose both dates and enter a reason.'))); return;
    }
    if (_end.text.compareTo(_start.text) < 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('End date must be on or after start date.'))); return;
    }
    setState(() => _sending = true);
    try {
      await ref.read(apiRepositoryProvider).post('/leave', data: {'startDate': _start.text, 'endDate': _end.text, 'leaveType': _leaveType, 'reason': _reason.text.trim()});
      _reason.clear(); _start.clear(); _end.clear();
      setState(_reload);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Leave request submitted.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Leave request failed: $e')));
    } finally { if (mounted) setState(() => _sending = false); }
  }
  @override
  void dispose() { _reason.dispose(); _start.dispose(); _end.dispose(); super.dispose(); }
  Widget _records(Future<List<Map<String,dynamic>>> future, String empty) => FutureBuilder<List<Map<String,dynamic>>>(future: future, builder: (context,s) {
    if (s.connectionState == ConnectionState.waiting) return const Center(child:CircularProgressIndicator());
    if (s.hasError) return GlassCard(child:Text('Unable to load records: ${s.error}'));
    if ((s.data ?? []).isEmpty) return GlassCard(child:Text(empty,style:const TextStyle(color:AppColors.muted)));
    return Column(children:s.data!.map((r)=>Padding(padding:const EdgeInsets.only(bottom:8),child:GlassCard(child:ListTile(
      contentPadding:EdgeInsets.zero,
      title:Text(fieldValue(r,['leaveType','eventType','reason','status'])),
      subtitle:Text(fieldValue(r,['startDate','occurredAt','proposedTime'])),
      trailing:Text(fieldValue(r,['status','state']),style:const TextStyle(color:AppColors.cyan,fontSize:10)),
    )))).toList());
  });
  @override
  Widget build(BuildContext context) => ListView(padding:const EdgeInsets.all(16),children:[
    const SectionTitle('Attendance & leave',subtitle:'Submit leave requests and review your attendance correction history.'),
    const SizedBox(height:12),
    GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('New leave request',style:TextStyle(fontWeight:FontWeight.w700,fontSize:16)),
      const SizedBox(height:10),
      DropdownButtonFormField<String>(initialValue:_leaveType,decoration:const InputDecoration(labelText:'Leave type'),items:const ['Annual','Sick','Casual','Unpaid','Other'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>_leaveType=v??'Annual')),
      const SizedBox(height:8),
      TextField(controller:_start,readOnly:true,onTap:()=>_date(_start),decoration:const InputDecoration(labelText:'Start date',suffixIcon:Icon(Icons.calendar_today))),
      const SizedBox(height:8),
      TextField(controller:_end,readOnly:true,onTap:()=>_date(_end),decoration:const InputDecoration(labelText:'End date',suffixIcon:Icon(Icons.calendar_today))),
      const SizedBox(height:8),
      TextField(controller:_reason,minLines:2,maxLines:4,decoration:const InputDecoration(labelText:'Reason')),
      const SizedBox(height:10),
      SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_sending?null:_submit,child:_sending?const CircularProgressIndicator():const Text('Submit leave request'))),
    ])),
    const SizedBox(height:18),const SectionTitle('My leave requests'),const SizedBox(height:8),
    _records(_leave,'No leave requests found.'),
    const SizedBox(height:18),const SectionTitle('Attendance corrections'),const SizedBox(height:8),
    _records(_corrections,'No attendance correction requests found.'),
  ]);
}
