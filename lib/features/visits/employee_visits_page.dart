import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/config/app_config.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
class EmployeeVisitsPage extends ConsumerStatefulWidget{
 const EmployeeVisitsPage({super.key});
 @override ConsumerState<EmployeeVisitsPage> createState()=>_EmployeeVisitsPageState();
}
class _EmployeeVisitsPageState extends ConsumerState<EmployeeVisitsPage>{
 late Future<List<Map<String,dynamic>>> _future;final Set<String> _busy={};
 @override void initState(){super.initState();_future=_load();}
 Future<List<Map<String,dynamic>>> _load()=>ref.read(apiRepositoryProvider).list('/visits/me');
 Future<Position> _position() async{
  if(!await Geolocator.isLocationServiceEnabled())throw Exception('Enable location services to record the visit location.');
  var p=await Geolocator.checkPermission();if(p==LocationPermission.denied)p=await Geolocator.requestPermission();
  if(p==LocationPermission.denied||p==LocationPermission.deniedForever)throw Exception('Location permission is required for visit tracking.');
  return Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high,timeLimit:Duration(seconds:18)));
 }
 Future<void> _transition(Map<String,dynamic> visit,String action) async{
  final id=fieldValue(visit,['id'],fallback:'');if(id.isEmpty||id=='—')return;
  setState(()=>_busy.add(id));
  try{
   final position=AppConfig.demoMode?null:await _position();
   await ref.read(apiRepositoryProvider).dio.patch('/visits/$id',data:{'action':action});
   if(position!=null){
    try{await ref.read(apiRepositoryProvider).dio.post('/visits/me/$id/location',data:{
     'latitude':position.latitude,'longitude':position.longitude,'accuracyMeters':position.accuracy,
     'capturedAt':DateTime.now().toUtc().toIso8601String(),'event':action,
    });}
    catch(e){_message('Visit $action was saved, but location evidence failed: $e');}
   }
   setState(()=>_future=_load());
  }catch(e){_message('Visit update failed: $e');}
  finally{if(mounted)setState(()=>_busy.remove(id));}
 }
 void _message(String v){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(v)));}
 @override Widget build(BuildContext context)=>FutureBuilder<List<Map<String,dynamic>>>(future:_future,builder:(context,s)=>RefreshIndicator(onRefresh:()async=>setState(()=>_future=_load()),child:ListView(padding:const EdgeInsets.all(16),children:[
  const SectionTitle('Assigned visits',subtitle:'Start and complete visits. Location is captured only during an explicit visit action.'),
  const SizedBox(height:12),
  if(s.connectionState==ConnectionState.waiting)const Center(child:CircularProgressIndicator())
  else if(s.hasError)GlassCard(child:Text('Visits unavailable: ${s.error}'))
  else if((s.data??[]).isEmpty)const GlassCard(child:Text('No visits are assigned to you.',style:TextStyle(color:AppColors.muted)))
  else ...s.data!.map((v){final id=fieldValue(v,['id'],fallback:'');final state=fieldValue(v,['state','status'],fallback:'Planned');final normalized=state.toLowerCase();final busy=_busy.contains(id);
   return Padding(padding:const EdgeInsets.only(bottom:10),child:GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(fieldValue(v,['title','name']),style:const TextStyle(fontWeight:FontWeight.w700,fontSize:16)),
    const SizedBox(height:7),Text('Planned: ${fieldValue(v,['plannedAt'])}',style:const TextStyle(color:AppColors.muted,fontSize:12)),
    const SizedBox(height:7),Text(state,style:const TextStyle(color:AppColors.cyan,fontSize:11)),
    const SizedBox(height:8),
    if(normalized=='planned')OutlinedButton.icon(onPressed:busy?null:()=>_transition(v,'start'),icon:const Icon(Icons.play_arrow),label:busy?const Text('Saving…'):const Text('Start visit')),
    if(normalized=='started')ElevatedButton.icon(onPressed:busy?null:()=>_transition(v,'complete'),icon:const Icon(Icons.check_circle_outline),label:busy?const Text('Saving…'):const Text('Complete visit')),
   ])));
  }),
 ])));
}
