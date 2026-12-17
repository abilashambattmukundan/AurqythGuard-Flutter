import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
class SchedulesPage extends ConsumerStatefulWidget{
 const SchedulesPage({super.key});
 @override ConsumerState<SchedulesPage> createState()=>_SchedulesPageState();
}
class _SchedulesPageState extends ConsumerState<SchedulesPage>{
 late Future<Map<String,dynamic>> _future;
 @override void initState(){super.initState();_future=ref.read(apiRepositoryProvider).get('/schedules/me');}
 @override Widget build(BuildContext context)=>FutureBuilder<Map<String,dynamic>>(future:_future,builder:(context,s)=>ListView(padding:const EdgeInsets.all(16),children:[
  const SectionTitle('My schedule',subtitle:'Your assigned working hours and schedule exceptions.'),
  const SizedBox(height:14),
  if(s.connectionState==ConnectionState.waiting)const Center(child:CircularProgressIndicator())
  else if(s.hasError)GlassCard(child:Text('Schedule unavailable: ${s.error}'))
  else ...[
   const SectionTitle('Weekly working hours'),const SizedBox(height:8),
   if((s.data?['schedules'] as List? ?? []).isEmpty)const GlassCard(child:Text('No weekly schedule has been published.',style:TextStyle(color:AppColors.muted)))
   else ...(s.data!['schedules'] as List).whereType<Map>().map((r)=>Padding(padding:const EdgeInsets.only(bottom:8),child:GlassCard(child:Row(children:[
    Expanded(child:Text(fieldValue(r,['dayOfWeek']),style:const TextStyle(fontWeight:FontWeight.w700))),
    Text('${fieldValue(r,['startTime'])} – ${fieldValue(r,['endTime'])}',style:const TextStyle(color:AppColors.cyan)),
   ])))),
   const SizedBox(height:16),const SectionTitle('Schedule exceptions'),const SizedBox(height:8),
   if((s.data?['exceptions'] as List? ?? []).isEmpty)const GlassCard(child:Text('No schedule exceptions.',style:TextStyle(color:AppColors.muted)))
   else ...(s.data!['exceptions'] as List).whereType<Map>().map((r)=>Padding(padding:const EdgeInsets.only(bottom:8),child:GlassCard(child:ListTile(
    contentPadding:EdgeInsets.zero,title:Text(fieldValue(r,['type'])),subtitle:Text('${fieldValue(r,['date'])} · ${fieldValue(r,['reason'])}'),
   )))),
  ],
 ]));
}