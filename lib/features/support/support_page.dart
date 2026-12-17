import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class SupportPage extends ConsumerStatefulWidget {
 const SupportPage({super.key});
 @override ConsumerState<SupportPage> createState()=>_SupportPageState();
}
class _SupportPageState extends ConsumerState<SupportPage>{
 final _subject=TextEditingController(),_description=TextEditingController();
 String _category='HR';bool _sending=false;
 late Future<List<Map<String,dynamic>>> _future;
 @override void initState(){super.initState();_future=_load();}
 Future<List<Map<String,dynamic>>> _load()=>ref.read(apiRepositoryProvider).list('/mobile/support-tickets');
 Future<void> _create() async{
  if(_subject.text.trim().isEmpty||_description.text.trim().isEmpty){_message('Enter a subject and description.');return;}
  setState(()=>_sending=true);
  try{
   await ref.read(apiRepositoryProvider).post('/mobile/support-tickets',data:{
    'title':'[$_category] ${_subject.text.trim()}','description':_description.text.trim(),
    'payload':{'category':_category,'subject':_subject.text.trim()}
   });
   _subject.clear();_description.clear();setState(()=>_future=_load());_message('Support ticket submitted.');
  }catch(e){_message('Ticket could not be submitted: $e');}
  finally{if(mounted)setState(()=>_sending=false);}
 }
 void _message(String value){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(value)));}
 @override void dispose(){_subject.dispose();_description.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
  const SectionTitle('Employee helpdesk',subtitle:'Raise a support request and follow its status.'),
  const SizedBox(height:14),
  GlassCard(child:Column(children:[
   TextField(controller:_subject,decoration:const InputDecoration(labelText:'Subject')),
   const SizedBox(height:10),
   DropdownButtonFormField<String>(initialValue:_category,decoration:const InputDecoration(labelText:'Category'),items:const ['HR','Payroll','Attendance','IT','Workplace','Other'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>_category=v??'HR')),
   const SizedBox(height:10),
   TextField(controller:_description,minLines:3,maxLines:5,decoration:const InputDecoration(labelText:'Description')),
   const SizedBox(height:12),
   SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_sending?null:_create,child:_sending?const CircularProgressIndicator():const Text('Create ticket'))),
  ])),
  const SizedBox(height:18),const SectionTitle('My tickets'),const SizedBox(height:10),
  FutureBuilder<List<Map<String,dynamic>>>(future:_future,builder:(context,s){
   if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
   if(s.hasError)return GlassCard(child:Text('Ticket history unavailable: ${s.error}'));
   if((s.data??[]).isEmpty)return const GlassCard(child:Text('No support tickets yet.',style:TextStyle(color:AppColors.muted)));
   return Column(children:s.data!.map((t)=>Padding(padding:const EdgeInsets.only(bottom:9),child:GlassCard(child:ListTile(
    contentPadding:EdgeInsets.zero,title:Text(fieldValue(t,['title'])),subtitle:Text(fieldValue(t,['description'])),
    trailing:Text(fieldValue(t,['status']),style:const TextStyle(color:AppColors.cyan,fontSize:10)),
   )))).toList());
  }),
 ]);
}
