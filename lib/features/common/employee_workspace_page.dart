import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class EmployeeWorkspacePage extends ConsumerStatefulWidget{
 const EmployeeWorkspacePage({super.key,required this.title,required this.subtitle,required this.category,required this.emptyMessage,this.allowCreate=true});
 final String title,subtitle,category,emptyMessage;final bool allowCreate;
 @override ConsumerState<EmployeeWorkspacePage> createState()=>_EmployeeWorkspacePageState();
}
class _EmployeeWorkspacePageState extends ConsumerState<EmployeeWorkspacePage>{
 final _title=TextEditingController(),_description=TextEditingController(),_details=TextEditingController();
 late Future<List<Map<String,dynamic>>> _future;bool _sending=false;final Set<String> _busy={};
 @override void initState(){super.initState();_future=_load();}
 Future<List<Map<String,dynamic>>> _load()=>ref.read(apiRepositoryProvider).list('/mobile/${widget.category}');
 Future<void> _create() async{
  if(_title.text.trim().isEmpty){_message('Enter a title.');return;}
  setState(()=>_sending=true);
  try{
   await ref.read(apiRepositoryProvider).post('/mobile/${widget.category}',data:{
    'title':_title.text.trim(),'description':_description.text.trim(),
    'payload':{'details':_details.text.trim()}
   });
   _title.clear();_description.clear();_details.clear();setState(()=>_future=_load());_message('Submitted successfully.');
  }catch(e){_message('Submission failed: $e');}
  finally{if(mounted)setState(()=>_sending=false);}
 }
 Future<void> _transition(Map<String,dynamic> item,String status) async{\n  final id=fieldValue(item,['id'],fallback:'');if(id.isEmpty||id=='—')return;\n  setState(()=>_busy.add(id));\n  try{await ref.read(apiRepositoryProvider).dio.patch('/mobile/${widget.category}/$id',data:{'status':status});setState(()=>_future=_load());}\n  catch(e){_message('Workflow update failed: $e');}\n  finally{if(mounted)setState(()=>_busy.remove(id));}\n }\n void _message(String v){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(v)));}
 @override void dispose(){_title.dispose();_description.dispose();_details.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
  SectionTitle(widget.title,subtitle:widget.subtitle),const SizedBox(height:14),
  if(widget.allowCreate)GlassCard(child:Column(children:[
   TextField(controller:_title,decoration:const InputDecoration(labelText:'Title')),
   const SizedBox(height:8),TextField(controller:_description,minLines:2,maxLines:3,decoration:const InputDecoration(labelText:'Description')),
   const SizedBox(height:8),TextField(controller:_details,minLines:2,maxLines:4,decoration:const InputDecoration(labelText:'Additional details')),
   const SizedBox(height:10),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_sending?null:_create,child:_sending?const CircularProgressIndicator():const Text('Submit'))),
  ])),
  const SizedBox(height:18),const SectionTitle('My records'),const SizedBox(height:8),
  FutureBuilder<List<Map<String,dynamic>>>(future:_future,builder:(context,s){
   if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
   if(s.hasError)return GlassCard(child:Text('Could not load records: ${s.error}'));
   if((s.data??[]).isEmpty)return GlassCard(child:Text(widget.emptyMessage,style:const TextStyle(color:AppColors.muted)));
   return Column(children:s.data!.map((r)=>Padding(padding:const EdgeInsets.only(bottom:8),child:GlassCard(child:ListTile(
    contentPadding:EdgeInsets.zero,leading:const Icon(Icons.assignment_outlined,color:AppColors.cyan),
    title:Text(fieldValue(r,['title'])),subtitle:Text(fieldValue(r,['description'])),
    trailing:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.end,children:[Text(fieldValue(r,['status']),style:const TextStyle(color:AppColors.cyan,fontSize:10)),const SizedBox(height:4),if(fieldValue(r,['status']).toLowerCase()=='assigned')TextButton(onPressed:_busy.contains(fieldValue(r,['id']))?null:()=>_transition(r,'Acknowledged'),child:const Text('Accept')),if(['submitted','acknowledged'].contains(fieldValue(r,['status']).toLowerCase()))TextButton(onPressed:_busy.contains(fieldValue(r,['id']))?null:()=>_transition(r,'InProgress'),child:const Text('Start')),if(fieldValue(r,['status']).toLowerCase()=='inprogress')TextButton(onPressed:_busy.contains(fieldValue(r,['id']))?null:()=>_transition(r,'Completed'),child:const Text('Complete'))]),
   )))).toList());
  }),
 ]);
}
