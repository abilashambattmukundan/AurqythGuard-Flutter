import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class DocumentsPage extends ConsumerStatefulWidget {
  const DocumentsPage({super.key});
  @override
  ConsumerState<DocumentsPage> createState() => _DocumentsPageState();
}
class _DocumentsPageState extends ConsumerState<DocumentsPage> {
  late Future<List<Map<String,dynamic>>> _future;
  final Set<String> _downloading={};
  @override
  void initState(){super.initState();_future=_load();}
  Future<List<Map<String,dynamic>>> _load()=>ref.read(apiRepositoryProvider).list('/documents/me');
  Future<void> _download(Map<String,dynamic> document) async {
    final id=fieldValue(document,['id'],fallback:'');
    if(id.isEmpty||id=='—')return;
    setState(()=>_downloading.add(id));
    try{
      final response=await ref.read(apiRepositoryProvider).dio.get('/documents/$id',options:Options(responseType:ResponseType.bytes));
      final dir=await getApplicationDocumentsDirectory();
      final safeName=fieldValue(document,['name'],fallback:'document-$id').replaceAll(RegExp(r'[^A-Za-z0-9._-]'),'_');
      final file=File('${dir.path}/$safeName');
      await file.writeAsBytes(response.data as List<int>,flush:true);
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Document saved in app storage: ${file.path}')));
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Document download failed: $e')));}
    finally{if(mounted)setState(()=>_downloading.remove(id));}
  }
  Future<void> _acknowledge(Map<String,dynamic> document) async {
    final id=fieldValue(document,['id'],fallback:'');
    if(id.isEmpty||id=='—')return;
    final accepted=await showDialog<bool>(context:context,builder:(context)=>AlertDialog(
      title:const Text('Acknowledge document'),
      content:Text('I confirm that I have read and acknowledge “${fieldValue(document,['name'])}” and the current file version.'),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('Cancel')),
        ElevatedButton(onPressed:()=>Navigator.pop(context,true),child:const Text('Acknowledge')),
      ],
    ));
    if(accepted!=true)return;
    setState(()=>_downloading.add('ack-$id'));
    try{
      await ref.read(apiRepositoryProvider).post('/documents/me/$id/acknowledge',data:{
        'acknowledge':true,'consentText':'I have read and acknowledge the current version of this document.'
      });
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Document acknowledgement recorded.')));
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Acknowledgement failed: $e')));
    }finally{if(mounted)setState(()=>_downloading.remove('ack-$id'));}
  }
  @override
  Widget build(BuildContext context)=>FutureBuilder<List<Map<String,dynamic>>>(future:_future,builder:(context,s)=>ListView(padding:const EdgeInsets.all(16),children:[
    const SectionTitle('My documents',subtitle:'Company documents assigned to your employee account.'),
    const SizedBox(height:14),
    if(s.connectionState==ConnectionState.waiting)const Center(child:CircularProgressIndicator())
    else if(s.hasError)GlassCard(child:Text('Documents could not be loaded: ${s.error}'))
    else if((s.data??[]).isEmpty)const GlassCard(child:Text('No employee documents found.',style:TextStyle(color:AppColors.muted)))
    else ...s.data!.map((d){
      final id=fieldValue(d,['id'],fallback:'');
      final busy=_downloading.contains(id);
      return Padding(padding:const EdgeInsets.only(bottom:9),child:GlassCard(child:ListTile(
        contentPadding:EdgeInsets.zero,
        leading:const Icon(Icons.description_outlined,color:AppColors.cyan),
        title:Text(fieldValue(d,['name','title'])),
        subtitle:Text('${fieldValue(d,['contentType'])} · ${fieldValue(d,['sizeBytes'])} bytes'),
        trailing:Wrap(spacing:0,children:[IconButton(tooltip:'Download',onPressed:busy?null:()=>_download(d),icon:busy?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.download_outlined,color:AppColors.cyan)),IconButton(tooltip:'Acknowledge',onPressed:_downloading.contains('ack-$id')?null:()=>_acknowledge(d),icon:const Icon(Icons.draw_outlined,color:AppColors.cyan))]),
      )));
    }),
    const SizedBox(height:8),
    const Text('Document acknowledgement records are bound to the current file SHA-256 digest and authenticated employee. This is an acknowledgement record, not a certificate-backed digital signature.',style:TextStyle(color:AppColors.muted,fontSize:11)),
  ]));
}
