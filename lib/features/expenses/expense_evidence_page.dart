import 'dart:io';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
class ExpenseEvidencePage extends ConsumerStatefulWidget{
 const ExpenseEvidencePage({super.key});
 @override ConsumerState<ExpenseEvidencePage> createState()=>_ExpenseEvidencePageState();
}
class _ExpenseEvidencePageState extends ConsumerState<ExpenseEvidencePage>{
 late Future<List<Map<String,dynamic>>> _future;final Set<String> _busy={};
 @override void initState(){super.initState();_future=ref.read(apiRepositoryProvider).list('/mobile/reimbursement-notes');}
 Future<void> _download(Map<String,dynamic> item) async{
  final id=fieldValue(item,['id'],fallback:'');final payload=item['payload'];
  if(id.isEmpty||payload is! Map){_message('Receipt reference is unavailable.');return;}
  final expenseId=payload['expenseId']?.toString();if(expenseId==null)return;
  setState(()=>_busy.add(id));
  try{
   final response=await ref.read(apiRepositoryProvider).dio.get('/expenses/me/$expenseId/evidence/$id',options:Options(responseType:ResponseType.bytes));
   final dir=await getApplicationDocumentsDirectory();final name=(payload['fileName']??'expense-receipt-$id').toString().replaceAll(RegExp(r'[^A-Za-z0-9._-]'),'_');
   final file=File('${dir.path}/$name');await file.writeAsBytes(response.data as List<int>,flush:true);_message('Receipt saved: ${file.path}');
  }catch(e){_message('Receipt download failed: $e');}
  finally{if(mounted)setState(()=>_busy.remove(id));}
 }
 void _message(String v){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(v)));}
 @override Widget build(BuildContext context)=>FutureBuilder<List<Map<String,dynamic>>>(future:_future,builder:(context,s)=>ListView(padding:const EdgeInsets.all(16),children:[
  const SectionTitle('Expense receipts',subtitle:'Download receipt files attached to your own expense claims.'),
  const SizedBox(height:12),
  if(s.connectionState==ConnectionState.waiting)const Center(child:CircularProgressIndicator())
  else if(s.hasError)GlassCard(child:Text('Receipts unavailable: ${s.error}'))
  else if((s.data??[]).isEmpty)const GlassCard(child:Text('No receipts uploaded.',style:TextStyle(color:AppColors.muted)))
  else ...s.data!.map((e){final id=fieldValue(e,['id'],fallback:'');final busy=_busy.contains(id);return Padding(padding:const EdgeInsets.only(bottom:8),child:GlassCard(child:ListTile(
   contentPadding:EdgeInsets.zero,leading:const Icon(Icons.receipt_long_outlined,color:AppColors.cyan),
   title:Text(fieldValue(e,['title'])),subtitle:Text(fieldValue(e,['description'])),
   trailing:IconButton(onPressed:busy?null:()=>_download(e),icon:busy?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.download_outlined,color:AppColors.cyan)),
  )));}),
 ]));
}
