import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
class LeavePage extends ConsumerStatefulWidget{
 const LeavePage({super.key});
 @override ConsumerState<LeavePage> createState()=>_LeavePageState();
}
class _LeavePageState extends ConsumerState<LeavePage>{
 late Future<List<Map<String,dynamic>>> _leave,_corrections,_exceptions,_attendance;
 final _leaveReason=TextEditingController(),_leaveStart=TextEditingController(),_leaveEnd=TextEditingController();
 final _correctionReason=TextEditingController();String _leaveType='Annual';String? _recordId;DateTime _proposedAt=DateTime.now();bool _sendingLeave=false,_sendingCorrection=false;
 @override void initState(){super.initState();_reload();}
 void _reload(){final api=ref.read(apiRepositoryProvider);_leave=api.list('/leave/me');_corrections=api.list('/attendance/corrections/me');_exceptions=api.list('/attendance/exceptions/me');_attendance=api.list('/attendance/me');}
 Future<void> _pickDate(TextEditingController c) async{final d=await showDatePicker(context:context,firstDate:DateTime.now(),lastDate:DateTime.now().add(const Duration(days:730)),initialDate:DateTime.now());if(d!=null&&mounted)setState(()=>c.text=d.toIso8601String().substring(0,10));}
 Future<void> _pickProposedTime() async{final d=await showDatePicker(context:context,firstDate:DateTime.now().subtract(const Duration(days:30)),lastDate:DateTime.now(),initialDate:_proposedAt);if(d==null||!mounted)return;final t=await showTimePicker(context:context,initialTime:TimeOfDay.fromDateTime(_proposedAt));if(t!=null&&mounted)setState(()=>_proposedAt=DateTime(d.year,d.month,d.day,t.hour,t.minute));}
 void _message(String v){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(v)));}
 Future<void> _submitLeave() async{
  if(_leaveStart.text.isEmpty||_leaveEnd.text.isEmpty||_leaveReason.text.trim().isEmpty){_message('Choose leave dates and enter a reason.');return;}
  if(_leaveEnd.text.compareTo(_leaveStart.text)<0){_message('End date must be on or after start date.');return;}
  setState(()=>_sendingLeave=true);
  try{await ref.read(apiRepositoryProvider).post('/leave',data:{'startDate':_leaveStart.text,'endDate':_leaveEnd.text,'leaveType':_leaveType,'reason':_leaveReason.text.trim()});
   _leaveReason.clear();_leaveStart.clear();_leaveEnd.clear();setState(_reload);_message('Leave request submitted.');
  }catch(e){_message('Leave request failed: $e');}
  finally{if(mounted)setState(()=>_sendingLeave=false);}
 }
 Future<void> _submitCorrection() async{
  if(_recordId==null||_correctionReason.text.trim().isEmpty){_message('Select an attendance event and enter a correction reason.');return;}
  setState(()=>_sendingCorrection=true);
  try{await ref.read(apiRepositoryProvider).post('/attendance/corrections',data:{'attendanceRecordId':_recordId,'proposedTime':_proposedAt.toUtc().toIso8601String(),'reason':_correctionReason.text.trim()});
   _correctionReason.clear();setState(_reload);_message('Attendance correction request submitted.');
  }catch(e){_message('Correction request failed: $e');}
  finally{if(mounted)setState(()=>_sendingCorrection=false);}
 }
 Widget _records(Future<List<Map<String,dynamic>>> future,String empty)=>FutureBuilder<List<Map<String,dynamic>>>(future:future,builder:(context,s){
  if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
  if(s.hasError)return GlassCard(child:Text('Unable to load records: ${s.error}'));
  if((s.data??[]).isEmpty)return GlassCard(child:Text(empty,style:const TextStyle(color:AppColors.muted)));
  return Column(children:s.data!.map((r)=>Padding(padding:const EdgeInsets.only(bottom:8),child:GlassCard(child:ListTile(
   contentPadding:EdgeInsets.zero,title:Text(fieldValue(r,['leaveType','eventType','reason','type'])),
   subtitle:Text(fieldValue(r,['startDate','occurredAt','date','proposedTime'])),
   trailing:Text(fieldValue(r,['status','state']),style:const TextStyle(color:AppColors.cyan,fontSize:10)),
  )))).toList());
 });
 @override void dispose(){_leaveReason.dispose();_leaveStart.dispose();_leaveEnd.dispose();_correctionReason.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
  const SectionTitle('Attendance & leave',subtitle:'Submit leave and correction requests, and review attendance exceptions.'),
  const SizedBox(height:12),
  GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('New leave request',style:TextStyle(fontWeight:FontWeight.w700,fontSize:16)),
   const SizedBox(height:10),
   DropdownButtonFormField<String>(initialValue:_leaveType,decoration:const InputDecoration(labelText:'Leave type'),items:const ['Annual','Sick','Casual','Unpaid','Other'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>_leaveType=v??'Annual')),
   const SizedBox(height:8),TextField(controller:_leaveStart,readOnly:true,onTap:()=>_pickDate(_leaveStart),decoration:const InputDecoration(labelText:'Start date',suffixIcon:Icon(Icons.calendar_today))),
   const SizedBox(height:8),TextField(controller:_leaveEnd,readOnly:true,onTap:()=>_pickDate(_leaveEnd),decoration:const InputDecoration(labelText:'End date',suffixIcon:Icon(Icons.calendar_today))),
   const SizedBox(height:8),TextField(controller:_leaveReason,minLines:2,maxLines:4,decoration:const InputDecoration(labelText:'Reason')),
   const SizedBox(height:10),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_sendingLeave?null:_submitLeave,child:_sendingLeave?const CircularProgressIndicator():const Text('Submit leave request'))),
  ])),
  const SizedBox(height:18),const SectionTitle('Attendance correction'),const SizedBox(height:8),
  GlassCard(child:Column(children:[
   FutureBuilder<List<Map<String,dynamic>>>(future:_attendance,builder:(context,s){
    final rows=s.data??[];
    return DropdownButtonFormField<String>(initialValue:_recordId,decoration:const InputDecoration(labelText:'Attendance event to correct'),items:rows.map((r)=>DropdownMenuItem(value:fieldValue(r,['id']),child:Text('${fieldValue(r,['eventType'])} · ${fieldValue(r,['occurredAt'])}'))).toList(),onChanged:s.hasError||rows.isEmpty?null:(v)=>setState(()=>_recordId=v));
   }),
   const SizedBox(height:8),OutlinedButton.icon(onPressed:_pickProposedTime,icon:const Icon(Icons.access_time),label:Text('Proposed time: ${_proposedAt.toLocal().toString().substring(0,16)}')),
   const SizedBox(height:8),TextField(controller:_correctionReason,minLines:2,maxLines:3,decoration:const InputDecoration(labelText:'Correction reason')),
   const SizedBox(height:10),SizedBox(width:double.infinity,child:OutlinedButton(onPressed:_sendingCorrection?null:_submitCorrection,child:_sendingCorrection?const CircularProgressIndicator():const Text('Submit correction'))),
  ])),
  const SizedBox(height:18),const SectionTitle('My leave requests'),const SizedBox(height:8),_records(_leave,'No leave requests found.'),
  const SizedBox(height:18),const SectionTitle('Attendance corrections'),const SizedBox(height:8),_records(_corrections,'No correction requests found.'),
  const SizedBox(height:18),const SectionTitle('Attendance exceptions'),const SizedBox(height:8),_records(_exceptions,'No attendance exceptions found.'),
 ]);
}
