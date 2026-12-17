import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
class PayslipsPage extends ConsumerStatefulWidget{
 const PayslipsPage({super.key});
 @override ConsumerState<PayslipsPage> createState()=>_PayslipsPageState();
}
class _PayslipsPageState extends ConsumerState<PayslipsPage>{
 late Future<List<Map<String,dynamic>>> _future;
 final Set<String> _busy={};
 @override void initState(){super.initState();_future=ref.read(apiRepositoryProvider).list('/payroll/me');}
 Future<void> _download(Map<String,dynamic> p) async{
  final id=fieldValue(p,['id'],fallback:'');if(id.isEmpty||id=='—')return;
  setState(()=>_busy.add(id));
  try{
   final response=await ref.read(apiRepositoryProvider).dio.get('/payroll/me/$id/pdf',options:Options(responseType:ResponseType.bytes));
   final dir=await getApplicationDocumentsDirectory();
   final file=File('${dir.path}/payslip-${fieldValue(p,['year'])}-${fieldValue(p,['month'])}.pdf');
   await file.writeAsBytes(response.data as List<int>,flush:true);
   if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Payslip saved: ${file.path}')));
  }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Payslip download failed: $e')));}
  finally{if(mounted)setState(()=>_busy.remove(id));}
 }
 @override Widget build(BuildContext context)=>FutureBuilder<List<Map<String,dynamic>>>(future:_future,builder:(context,s)=>ListView(padding:const EdgeInsets.all(16),children:[
  const SectionTitle('My payroll records',subtitle:'Published payroll statements and PDF downloads.'),
  const SizedBox(height:16),
  if(s.connectionState==ConnectionState.waiting)const Center(child:CircularProgressIndicator())
  else if(s.hasError)GlassCard(child:Text('Payroll records could not be loaded: ${s.error}'))
  else if((s.data??[]).isEmpty)const GlassCard(child:Text('No published payroll records are available.',style:TextStyle(color:AppColors.muted)))
  else ...s.data!.map((p){final id=fieldValue(p,['id'],fallback:'');final busy=_busy.contains(id);return Padding(padding:const EdgeInsets.only(bottom:10),child:GlassCard(child:Row(children:[
   const Icon(Icons.receipt_long_outlined,color:AppColors.cyan,size:28),const SizedBox(width:12),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('${fieldValue(p,['month'])}/${fieldValue(p,['year'])}',style:const TextStyle(fontWeight:FontWeight.w700)),
    const SizedBox(height:4),Text('Net amount: ${fieldValue(p,['netAmount'])} ${fieldValue(p,['currency'])}',style:const TextStyle(color:AppColors.muted,fontSize:12)),
    Text(fieldValue(p,['reference']),style:const TextStyle(color:AppColors.muted,fontSize:10)),
   ])),
   IconButton(onPressed:busy?null:()=>_download(p),icon:busy?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.picture_as_pdf_outlined,color:AppColors.cyan)),
  ])));}),
  const SizedBox(height:8),const Text('PDFs are generated only for published payroll records and scoped to the signed-in employee.',style:TextStyle(color:AppColors.muted,fontSize:11)),
 ]));
}
