import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
class CustomerVerificationPage extends ConsumerStatefulWidget{
 const CustomerVerificationPage({super.key});
 @override ConsumerState<CustomerVerificationPage> createState()=>_CustomerVerificationPageState();
}
class _CustomerVerificationPageState extends ConsumerState<CustomerVerificationPage>{
 final _reference=TextEditingController(),_email=TextEditingController(),_code=TextEditingController();
 String? _challengeId;bool _busy=false,_verified=false;DateTime? _expires;
 void _message(String v){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(v)));}
 Future<void> _request() async{
  if(_reference.text.trim().isEmpty||_email.text.trim().isEmpty){_message('Enter customer reference and email.');return;}
  setState(()=>_busy=true);
  try{final response=await ref.read(apiRepositoryProvider).post('/customer-verifications/challenges',data:{'customerReference':_reference.text.trim(),'email':_email.text.trim()});
   final r=Map<String,dynamic>.from(response.data as Map);
   setState(() {_challengeId=r['id']?.toString();_expires=DateTime.tryParse(r['expiresAt']?.toString()??'');_verified=false;_code.clear();});
   _message('Verification code delivery has been queued. It expires in five minutes.');
  }catch(e){_message('Could not start verification: $e');}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 Future<void> _verify() async{
  if(_challengeId==null||_code.text.trim().length!=6){_message('Enter the six-digit code.');return;}
  setState(()=>_busy=true);
  try{await ref.read(apiRepositoryProvider).post('/customer-verifications/$_challengeId/verify',data:{'code':_code.text.trim()});
   setState(()=>_verified=true);_message('Customer email verified successfully.');
  }catch(e){_message('Verification failed: $e');}
  finally{if(mounted)setState(()=>_busy=false);}
 }
 @override void dispose(){_reference.dispose();_email.dispose();_code.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
  const SectionTitle('Customer verification',subtitle:'Verify customer email possession using an expiring one-time code.'),
  const SizedBox(height:12),
  GlassCard(child:Column(children:[
   TextField(controller:_reference,decoration:const InputDecoration(labelText:'Customer reference')),
   const SizedBox(height:8),TextField(controller:_email,keyboardType:TextInputType.emailAddress,decoration:const InputDecoration(labelText:'Customer email')),
   const SizedBox(height:10),SizedBox(width:double.infinity,child:ElevatedButton(onPressed:_busy?null:_request,child:_busy?const CircularProgressIndicator():const Text('Send verification code'))),
   if(_challengeId!=null)...[
    const Divider(height:24),
    Text('Challenge expires: ${_expires?.toLocal()??'within 5 minutes'}',style:const TextStyle(color:AppColors.muted,fontSize:11)),
    TextField(controller:_code,keyboardType:TextInputType.number,maxLength:6,decoration:const InputDecoration(labelText:'Six-digit verification code')),
    SizedBox(width:double.infinity,child:OutlinedButton(onPressed:_busy||_verified?null:_verify,child:_verified?const Text('Verified'):const Text('Verify customer'))),
   ],
  ])),
  const SizedBox(height:10),const Text('Codes are hashed at rest, expire after five minutes, allow at most five attempts and cannot be reused. Delivery requires a configured email notification provider.',style:TextStyle(color:AppColors.muted,fontSize:11,height:1.5)),
 ]);
}
