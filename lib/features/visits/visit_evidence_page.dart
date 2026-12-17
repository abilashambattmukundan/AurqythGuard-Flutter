import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class VisitEvidencePage extends ConsumerStatefulWidget{
 const VisitEvidencePage({super.key});
 @override ConsumerState<VisitEvidencePage> createState()=>_VisitEvidencePageState();
}
class _VisitEvidencePageState extends ConsumerState<VisitEvidencePage>{
 late Future<List<Map<String,dynamic>>> _visits,_evidence;
 String? _visitId;PlatformFile? _file;final _caption=TextEditingController();bool _busy=false;
 @override void initState(){super.initState();_visits=ref.read(apiRepositoryProvider).list('/visits/me');_evidence=ref.read(apiRepositoryProvider).list('/mobile/visit-evidence');}
 Future<void> _pick() async{final result=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['pdf','jpg','jpeg','png'],withData:false);if(result!=null&&mounted)setState(()=>_file=result.files.single);}
 Future<void> _upload() async{
  if(_visitId==null||_file?.path==null){_message('Select a visit and an evidence file.');return;}
  setState(()=>_busy=true);
  try{
   final form=FormData.fromMap({'file':await MultipartFile.fromFile(_file!.path!,filename:_file!.name),'caption':_caption.text.trim()});
   await ref.read(apiRepositoryProvider).dio.post('/visits/me/$_visitId/evidence',data:form);
   _caption.clear();setState(() {_file=null;_evidence=ref.read(apiRepositoryProvider).list('/mobile/visit-evidence');});
   _message('Visit evidence uploaded securely.');
  }catch(e){_message('Evidence upload failed: $e');}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 void _message(String v){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(v)));}
 @override void dispose(){_caption.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
  const SectionTitle('Visit evidence',subtitle:'Upload supporting PDF or image evidence for one of your assigned visits.'),
  const SizedBox(height:12),
  GlassCard(child:Column(children:[
   FutureBuilder<List<Map<String,dynamic>>>(future:_visits,builder:(context,s){
    final rows=s.data??[];
    return DropdownButtonFormField<String>(initialValue:_visitId,decoration:const InputDecoration(labelText:'Visit'),items:rows.map((v)=>DropdownMenuItem(value:fieldValue(v,['id']),child:Text(fieldValue(v,['title'])))).toList(),onChanged:s.hasError||rows.isEmpty?null:(v)=>setState(()=>_visitId=v));
   }),
   const SizedBox(height:8),TextField(controller:_caption,decoration:const InputDecoration(labelText:'Evidence description')),
   const SizedBox(height:8),OutlinedButton.icon(onPressed:_busy?null:_pick,icon:const Icon(Icons.attach_file),label:Text(_file?.name??'Choose PDF or image')),
   const SizedBox(height:10),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_busy?null:_upload,child:_busy?const CircularProgressIndicator():const Text('Upload evidence'))),
  ])),
  const SizedBox(height:18),const SectionTitle('Uploaded evidence'),const SizedBox(height:8),
  FutureBuilder<List<Map<String,dynamic>>>(future:_evidence,builder:(context,s){
   if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
   if(s.hasError)return GlassCard(child:Text('Evidence list unavailable: ${s.error}'));
   if((s.data??[]).isEmpty)return const GlassCard(child:Text('No visit evidence uploaded.',style:TextStyle(color:AppColors.muted)));
   return Column(children:s.data!.map((e)=>Padding(padding:const EdgeInsets.only(bottom:8),child:GlassCard(child:ListTile(
    contentPadding:EdgeInsets.zero,leading:const Icon(Icons.verified_outlined,color:AppColors.cyan),
    title:Text(fieldValue(e,['title'])),subtitle:Text(fieldValue(e,['description'])),
    trailing:Text(fieldValue(e,['status']),style:const TextStyle(color:AppColors.cyan,fontSize:10)),
   )))).toList());
  }),
  const SizedBox(height:8),const Text('Uploads are limited to PDF, PNG and JPEG and are scoped to the authenticated employee and visit.',style:TextStyle(color:AppColors.muted,fontSize:11)),
 ]);
}
