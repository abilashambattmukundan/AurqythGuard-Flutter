import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
class CrmLeadsPage extends ConsumerStatefulWidget{
 const CrmLeadsPage({super.key});
 @override ConsumerState<CrmLeadsPage> createState()=>_CrmLeadsPageState();
}
class _CrmLeadsPageState extends ConsumerState<CrmLeadsPage>{
 late Future<List<Map<String,dynamic>>> _future;String? _leadId;final _notes=TextEditingController();DateTime _scheduled=DateTime.now().add(const Duration(days:1));bool _busy=false;
 @override void initState(){super.initState();_future=_load();}
 Future<List<Map<String,dynamic>>> _load()=>ref.read(apiRepositoryProvider).list('/crm/leads/me');
 Future<void> _followUp() async{
  if(_leadId==null||_notes.text.trim().isEmpty){_message('Choose a lead and enter follow-up notes.');return;}
  setState(()=>_busy=true);
  try{await ref.read(apiRepositoryProvider).post('/crm/leads/$_leadId/follow-ups/me',data:{
   'title':'Customer follow-up','description':_notes.text.trim(),'payload':{'scheduledAt':_scheduled.toUtc().toIso8601String()}
  });_notes.clear();_message('Follow-up scheduled.');}
  catch(e){_message('Could not schedule follow-up: $e');}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 Future<void> _pickDate() async{final d=await showDatePicker(context:context,firstDate:DateTime.now(),lastDate:DateTime.now().add(const Duration(days:365)),initialDate:_scheduled);if(d!=null&&mounted)setState(()=>_scheduled=DateTime(d.year,d.month,d.day,_scheduled.hour,_scheduled.minute));}
 void _message(String v){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(v)));}
 @override void dispose(){_notes.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>FutureBuilder<List<Map<String,dynamic>>>(future:_future,builder:(context,s)=>ListView(padding:const EdgeInsets.all(16),children:[
  const SectionTitle('My CRM leads',subtitle:'Leads assigned to your employee account and follow-up scheduling.'),
  const SizedBox(height:12),
  if(s.connectionState==ConnectionState.waiting)const Center(child:CircularProgressIndicator())
  else if(s.hasError)GlassCard(child:Text('CRM leads unavailable: ${s.error}'))
  else if((s.data??[]).isEmpty)const GlassCard(child:Text('No leads are assigned to you.',style:TextStyle(color:AppColors.muted)))
  else ...s.data!.map((lead)=>Padding(padding:const EdgeInsets.only(bottom:8),child:GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(fieldValue(lead,['companyName']),style:const TextStyle(fontWeight:FontWeight.w700,fontSize:15)),
   const SizedBox(height:4),Text(fieldValue(lead,['contactName']),style:const TextStyle(color:AppColors.muted)),
   const SizedBox(height:5),Row(children:[Expanded(child:Text(fieldValue(lead,['email']),style:const TextStyle(fontSize:11))),Text(fieldValue(lead,['status']),style:const TextStyle(color:AppColors.cyan,fontSize:10))]),
  ])))),
  if((s.data??[]).isNotEmpty)...[
   const SizedBox(height:12),const SectionTitle('Schedule follow-up'),const SizedBox(height:8),
   GlassCard(child:Column(children:[
    DropdownButtonFormField<String>(initialValue:_leadId,decoration:const InputDecoration(labelText:'Assigned lead'),items:s.data!.map((l)=>DropdownMenuItem(value:fieldValue(l,['id']),child:Text(fieldValue(l,['companyName'])))).toList(),onChanged:(v)=>setState(()=>_leadId=v)),
    const SizedBox(height:8),TextField(controller:_notes,minLines:2,maxLines:4,decoration:const InputDecoration(labelText:'Follow-up notes')),
    const SizedBox(height:8),OutlinedButton.icon(onPressed:_pickDate,icon:const Icon(Icons.calendar_today),label:Text('Scheduled: ${_scheduled.toLocal().toString().substring(0,16)}')),
    const SizedBox(height:8),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_busy?null:_followUp,child:_busy?const CircularProgressIndicator():const Text('Schedule follow-up'))),
   ])),
  ],
 ]));
}
