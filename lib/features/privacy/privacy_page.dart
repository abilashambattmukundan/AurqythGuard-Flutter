import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/notifications/push_registration_service.dart';
class PrivacyPage extends ConsumerStatefulWidget{
 const PrivacyPage({super.key});
 @override ConsumerState<PrivacyPage> createState()=>_PrivacyPageState();
}
class _PrivacyPageState extends ConsumerState<PrivacyPage>{
 bool _attendance=true,_visits=true,_push=true,_updates=false,_loading=true,_saving=false;
 @override void initState(){super.initState();_load();}
 Future<void> _load() async{
  try{final p=await ref.read(apiRepositoryProvider).get('/privacy/me');
   if(mounted)setState(() {_attendance=p['locationForAttendance']!=false;_visits=p['locationForVisits']!=false;_push=p['pushNotifications']!=false;_updates=p['productUpdates']==true;_loading=false;});
  }catch(e){if(mounted)setState(()=>_loading=false);_message('Could not load preferences: $e');}
 }
 void _message(String v){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(v)));}
 Future<void> _save() async{
  setState(()=>_saving=true);
  try{final dio=ref.read(apiRepositoryProvider).dio;await dio.put('/privacy/me',data:{'locationForAttendance':_attendance,'locationForVisits':_visits,'pushNotifications':_push,'productUpdates':_updates});if(_push){await PushRegistrationService.register(dio);}else{await PushRegistrationService.unregister(dio);}_message('Privacy preferences saved.');}
  catch(e){_message('Could not save preferences: $e');}
  finally{if(mounted)setState(()=>_saving=false);}
 }
 Widget _switch(String title,String subtitle,bool value,ValueChanged<bool> change)=>SwitchListTile(value:value,onChanged:change,title:Text(title),subtitle:Text(subtitle,style:const TextStyle(color:AppColors.muted,fontSize:11)),activeThumbColor:AppColors.cyan,contentPadding:EdgeInsets.zero);
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
  const SectionTitle('Privacy & data',subtitle:'Control optional employee app preferences. Organisation policies and legal obligations still apply.'),
  const SizedBox(height:14),
  if(_loading)const Center(child:CircularProgressIndicator()) else GlassCard(child:Column(children:[
   _switch('Location for attendance','Allow location to be attached when you explicitly record GPS attendance.',_attendance,(v)=>setState(()=>_attendance=v)),
   _switch('Location for visits','Allow location for explicit customer visit actions.',_visits,(v)=>setState(()=>_visits=v)),
   _switch('Push notifications','Receive operational alerts on this device.',_push,(v)=>setState(()=>_push=v)),
   _switch('Product updates','Receive optional product and feature announcements.',_updates,(v)=>setState(()=>_updates=v)),
   const SizedBox(height:12),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_saving?null:_save,child:_saving?const CircularProgressIndicator():const Text('Save preferences'))),
  ])),
  const SizedBox(height:12),
  const Text('These settings do not disable legally required processing or organisation attendance controls. Location must only be requested for an explicit action, not collected continuously.',style:TextStyle(color:AppColors.muted,fontSize:11,height:1.5)),
 ]);
}