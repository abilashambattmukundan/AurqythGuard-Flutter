import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
class NotificationsPage extends ConsumerStatefulWidget{
 const NotificationsPage({super.key});
 @override ConsumerState<NotificationsPage> createState()=>_NotificationsPageState();
}
class _NotificationsPageState extends ConsumerState<NotificationsPage>{
 late Future<List<Map<String,dynamic>>> _future;final Set<String> _busy={};
 @override void initState(){super.initState();_future=_load();}
 Future<List<Map<String,dynamic>>> _load()=>ref.read(apiRepositoryProvider).list('/mobile/notifications');
 Future<void> _ack(Map<String,dynamic> item) async{
  final id=fieldValue(item,['id'],fallback:'');if(id.isEmpty||id=='—')return;
  setState(()=>_busy.add(id));
  try{await ref.read(apiRepositoryProvider).dio.patch('/mobile/notifications/$id',data:{'status':'Acknowledged'});setState(()=>_future=_load());}
  catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Could not acknowledge notification: $e')));}
  finally{if(mounted)setState(()=>_busy.remove(id));}
 }
 @override Widget build(BuildContext context)=>FutureBuilder<List<Map<String,dynamic>>>(future:_future,builder:(context,s)=>ListView(padding:const EdgeInsets.all(16),children:[
  const SectionTitle('Notifications',subtitle:'Operational alerts, approvals and company announcements.'),
  const SizedBox(height:12),
  if(s.connectionState==ConnectionState.waiting)const Center(child:CircularProgressIndicator())
  else if(s.hasError)GlassCard(child:Text('Notifications unavailable: ${s.error}'))
  else if((s.data??[]).isEmpty)const GlassCard(child:Text('You are all caught up.',style:TextStyle(color:AppColors.muted)))
  else ...s.data!.map((n){final id=fieldValue(n,['id'],fallback:'');final status=fieldValue(n,['status']);final read=status=='Acknowledged';final busy=_busy.contains(id);
   return Padding(padding:const EdgeInsets.only(bottom:9),child:GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Expanded(child:Text(fieldValue(n,['title']),style:const TextStyle(fontWeight:FontWeight.w700))),Text(status,style:const TextStyle(color:AppColors.cyan,fontSize:10))]),
    const SizedBox(height:6),Text(fieldValue(n,['description']),style:const TextStyle(color:AppColors.muted,fontSize:12)),
    if(!read)Align(alignment:Alignment.centerRight,child:TextButton(onPressed:busy?null:()=>_ack(n),child:busy?const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2)):const Text('Mark as read'))),
   ])));
  }),
 ]));
}
