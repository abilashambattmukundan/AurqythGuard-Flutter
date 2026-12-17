import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
class RequestsPage extends ConsumerStatefulWidget{
 const RequestsPage({super.key});
 @override ConsumerState<RequestsPage> createState()=>_RequestsPageState();
}
class _RequestsPageState extends ConsumerState<RequestsPage>{
 final _description=TextEditingController();String _category='General';bool _sending=false;
 late Future<List<Map<String,dynamic>>> _future;
 @override void initState(){super.initState();_future=_load();}
 Future<List<Map<String,dynamic>>> _load()=>ref.read(apiRepositoryProvider).list('/requests/me');
 Future<void> _submit() async{
  if(_description.text.trim().isEmpty){_message('Describe your request.');return;}
  setState(()=>_sending=true);
  try{await ref.read(apiRepositoryProvider).post('/requests/me',data:{'category':_category,'description':_description.text.trim()});
   _description.clear();setState(()=>_future=_load());_message('Request submitted.');
  }catch(e){_message('Request submission failed: $e');}
  finally{if(mounted)setState(()=>_sending=false);}
 }
 void _message(String v){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(v)));}
 @override void dispose(){_description.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
  const SectionTitle('My requests',subtitle:'Submit HR and workplace requests and follow their resolution.'),
  const SizedBox(height:14),
  GlassCard(child:Column(children:[
   DropdownButtonFormField<String>(initialValue:_category,decoration:const InputDecoration(labelText:'Request category'),items:const ['General','HR','Payroll','Permission','Schedule exception','Shift change','Travel','Complaint','Resignation','Equipment','Other'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>_category=v??'General')),
   const SizedBox(height:10),TextField(controller:_description,minLines:3,maxLines:6,decoration:const InputDecoration(labelText:'Request details')),
   const SizedBox(height:12),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_sending?null:_submit,child:_sending?const CircularProgressIndicator():const Text('Submit request'))),
  ])),
  const SizedBox(height:18),const SectionTitle('Request history'),const SizedBox(height:8),
  FutureBuilder<List<Map<String,dynamic>>>(future:_future,builder:(context,s){
   if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
   if(s.hasError)return GlassCard(child:Text('Request history unavailable: ${s.error}'));
   if((s.data??[]).isEmpty)return const GlassCard(child:Text('No requests have been submitted.',style:TextStyle(color:AppColors.muted)));
   return Column(children:s.data!.map((r)=>Padding(padding:const EdgeInsets.only(bottom:8),child:GlassCard(child:ListTile(
    contentPadding:EdgeInsets.zero,title:Text(fieldValue(r,['category'])),subtitle:Text(fieldValue(r,['description'])),
    trailing:Text(fieldValue(r,['status']),style:const TextStyle(color:AppColors.cyan,fontSize:10)),
   )))).toList());
  }),
 ]);
}
