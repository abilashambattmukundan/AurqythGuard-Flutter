import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';
import '../../core/network/api_client.dart';
import '../../core/config/app_config.dart';
import '../../core/network/api_data.dart';
import '../../core/storage/attendance_outbox.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/async_state.dart';
import '../../core/widgets/glass_card.dart';

final attendanceOutboxProvider=Provider<AttendanceOutbox>((ref)=>AttendanceOutbox(const FlutterSecureStorage(
  aOptions:AndroidOptions(encryptedSharedPreferences:true),
  iOptions:IOSOptions(accessibility:KeychainAccessibility.first_unlock),
)));
class AttendancePage extends ConsumerStatefulWidget{
  const AttendancePage({super.key});
  @override ConsumerState<AttendancePage> createState()=>_AttendancePageState();
}
class _AttendancePageState extends ConsumerState<AttendancePage>{
  Map<String,dynamic>? _attendance,_identity;
  bool _loading=true,_busy=false;
  String? _error,_qrValue;
  int _pending=0;
  StreamSubscription<List<ConnectivityResult>>? _connectivity;
  @override void initState(){super.initState();_refresh();_connectivity=Connectivity().onConnectivityChanged.listen((v){if(v.any((x)=>x!=ConnectivityResult.none))_syncOutbox();});}
  @override void dispose(){unawaited(_connectivity?.cancel());super.dispose();}
  Future<void> _refresh() async{
    if(mounted)setState(()=>_loading=true);
    try{
      final dio=ref.read(dioProvider);
      final results=await Future.wait([dio.get('/attendance/me'),ref.read(apiRepositoryProvider).get('/identity/me')]);
      final raw=results[0].data;
      final rows=raw is List?raw.whereType<Map>().map((e)=>Map<String,dynamic>.from(e)).toList():recordsFrom(raw);
      rows.sort((a,b)=>(DateTime.tryParse(fieldValue(a,['occurredAt']))??DateTime(1970)).compareTo(DateTime.tryParse(fieldValue(b,['occurredAt']))??DateTime(1970)));
      final now=DateTime.now();
      final today=rows.where((e){final d=DateTime.tryParse(fieldValue(e,['occurredAt']))?.toLocal();return d!=null&&d.year==now.year&&d.month==now.month&&d.day==now.day;}).toList();
      String? checkIn,checkOut;String lastEvent='';
      for(final e in today){final t=fieldValue(e,['eventType']).toLowerCase();lastEvent=t;if(t=='checkin')checkIn=fieldValue(e,['occurredAt']);if(t=='checkout')checkOut=fieldValue(e,['occurredAt']);}
      _attendance={'checkInAt':checkIn,'checkOutAt':checkOut,'lastEvent':lastEvent,'status':today.isEmpty?'Not checked in':fieldValue(today.last,['status'])};
      _identity=Map<String,dynamic>.from(results[1].data as Map);
      _pending=(await ref.read(attendanceOutboxProvider).pending()).length;
      _error=null;
    }catch(e){_error=e.toString();}
    if(mounted)setState(()=>_loading=false);
  }
  Future<void> _scanQr() async{
    final value=await showModalBottomSheet<String>(context:context,isScrollControlled:true,builder:(_)=>SizedBox(height:MediaQuery.sizeOf(context).height*.72,child:MobileScanner(onDetect:(capture){final raw=capture.barcodes.isEmpty?null:capture.barcodes.first.rawValue;if(raw!=null&&raw.isNotEmpty)Navigator.of(context).pop(raw);})));
    if(value!=null&&mounted)setState(()=>_qrValue=value);
  }
  Future<Position> _position() async{
    if(!await Geolocator.isLocationServiceEnabled())throw Exception('Enable location services to record GPS attendance.');
    var p=await Geolocator.checkPermission();if(p==LocationPermission.denied)p=await Geolocator.requestPermission();
    if(p==LocationPermission.denied||p==LocationPermission.deniedForever)throw Exception('Location permission is required for GPS attendance.');
    return Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high,timeLimit:Duration(seconds:18)));
  }
  Future<void> _record(String action) async{
    if(_busy)return;setState(()=>_busy=true);final key=const Uuid().v4();
    try{
      final now=DateTime.now().toUtc().toIso8601String();
      if(action=='check-in'&&_qrValue!=null){
        final branch=fieldValue(_identity??{},['branchId'],fallback:'');
        if(branch.isEmpty||branch=='—')throw Exception('Your profile has no assigned branch; QR redemption is unavailable.');
        await ref.read(dioProvider).post('/attendance/qr-redeem',data:{'branchId':branch,'token':_qrValue,'idempotencyKey':key,'occurredAt':now});
        _qrValue=null;
      }else{
        final pos=AppConfig.demoMode?null:await _position();
        final payload=<String,dynamic>{'eventType':switch(action){'check-in'=>'CheckIn','check-out'=>'CheckOut','break-start'=>'BreakStart','break-end'=>'BreakEnd',_=>'CheckIn'},'occurredAt':now,'source':'Gps','idempotencyKey':key,
          if(pos!=null)'latitude':pos.latitude,'longitude':pos?.longitude,'accuracyMeters':pos?.accuracy};
        try{await ref.read(dioProvider).post('/attendance/events',data:payload);}
        on DioException catch(e){
          if(e.response!=null)rethrow;
          payload['source']='OfflineSync';
          await ref.read(attendanceOutboxProvider).enqueue(payload['eventType'] as String,payload,idempotencyKey:key);
          _show('Connection unavailable. Attendance event saved securely for synchronization.');
        }
      }
      await _refresh();
    }catch(e){_show(e.toString().replaceFirst('Exception: ',''));}
    finally{if(mounted)setState(()=>_busy=false);}
  }
  Future<void> _syncOutbox() async{
    try{
      final sent=await ref.read(attendanceOutboxProvider).synchronize((item)async{
        final payload=Map<String,dynamic>.from(item['payload'] as Map)..['source']='OfflineSync';
        await ref.read(dioProvider).post('/attendance/events',data:payload);
      });
      if(mounted&&sent>0){_show('$sent offline attendance event(s) synchronized.');await _refresh();}
    }catch(_){/* Failed events remain queued in original order. */}
  }
  void _show(String s){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));}
  @override Widget build(BuildContext context)=>AsyncStateView(loading:_loading,error:_error,onRetry:_refresh,child:RefreshIndicator(color:AppColors.cyan,onRefresh:_refresh,child:ListView(padding:const EdgeInsets.all(16),children:[
    const Text('FIELD WORKSPACE',style:TextStyle(color:AppColors.cyan,letterSpacing:1.7,fontSize:10,fontWeight:FontWeight.w800)),
    const SizedBox(height:7),const Text('Good to see you.',style:TextStyle(fontSize:28,fontWeight:FontWeight.w800)),
    const SizedBox(height:5),const Text('Your workday, verified and in sync.',style:TextStyle(color:AppColors.muted)),
    const SizedBox(height:20),
    GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(fieldValue(_identity??{},['branchName','branchCode'],fallback:'Assigned branch'),style:const TextStyle(color:AppColors.cyan,fontWeight:FontWeight.w700)),
      const SizedBox(height:8),const SectionTitle('Today’s attendance',subtitle:'GPS is requested only when you record an attendance event.'),
      const SizedBox(height:14),
      Row(children:[Expanded(child:_timeTile('CHECK IN',fieldValue(_attendance??{},['checkInAt']))),const SizedBox(width:10),Expanded(child:_timeTile('CHECK OUT',fieldValue(_attendance??{},['checkOutAt'])))]),
      const SizedBox(height:14),
      OutlinedButton.icon(onPressed:_busy?null:_scanQr,icon:const Icon(Icons.qr_code_scanner),label:Text(_qrValue==null?'Scan attendance QR challenge':'QR challenge captured')),
      const SizedBox(height:10),
      Row(children:[
        Expanded(child:ElevatedButton.icon(onPressed:_busy||(_attendance?['checkInAt']!=null)?null:()=>_record('check-in'),icon:const Icon(Icons.login),label:const Text('Check in'))),
        const SizedBox(width:8),
        Expanded(child:OutlinedButton.icon(onPressed:_busy||(_attendance?['checkInAt']==null)||(_attendance?['checkOutAt']!=null)||!['checkin','breakend'].contains(_attendance?['lastEvent'])?null:()=>_record('break-start'),icon:const Icon(Icons.coffee_outlined),label:const Text('Break'))),
      ]),
      const SizedBox(height:8),
      Row(children:[
        Expanded(child:OutlinedButton.icon(onPressed:_busy||_attendance?['lastEvent']!='breakstart'?true:false?null:()=>_record('break-end'),icon:const Icon(Icons.play_arrow),label:const Text('End break'))),
        const SizedBox(width:8),
        Expanded(child:OutlinedButton.icon(onPressed:_busy||(_attendance?['checkInAt']==null)||(_attendance?['checkOutAt']!=null)||!['checkin','breakend'].contains(_attendance?['lastEvent'])?null:()=>_record('check-out'),icon:const Icon(Icons.logout),label:const Text('Check out'))),
      ]),
      if(_busy)const Padding(padding:EdgeInsets.only(top:12),child:LinearProgressIndicator(color:AppColors.cyan)),
    ])),
    const SizedBox(height:14),
    Row(children:[Expanded(child:_metric('Attendance status',fieldValue(_attendance??{},['status']),Icons.verified_user_outlined)),const SizedBox(width:10),Expanded(child:_metric('Offline events','$_pending pending',Icons.sync))]),
    const SizedBox(height:14),
    GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const SectionTitle('Attendance privacy'),
      const SizedBox(height:8),
      const Text('Location is requested for an explicit GPS attendance action. The backend validates event order, employee schedule and configured branch geofence. QR challenges are redeemed once by the server.',style:TextStyle(color:AppColors.muted,fontSize:12,height:1.5)),
      TextButton.icon(onPressed:_pending==0?null:_syncOutbox,icon:const Icon(Icons.sync),label:const Text('Synchronize pending attendance')),
    ])),
  ])));
  Widget _timeTile(String l,String v)=>Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.white.withValues(alpha:.025),borderRadius:BorderRadius.circular(11)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(l,style:const TextStyle(fontSize:9,color:AppColors.muted,letterSpacing:1)),const SizedBox(height:7),Text(v,style:const TextStyle(fontWeight:FontWeight.w700,fontSize:13))]));
  Widget _metric(String l,String v,IconData i)=>GlassCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(i,color:AppColors.cyan),const SizedBox(height:12),Text(v,style:const TextStyle(fontWeight:FontWeight.w700)),const SizedBox(height:3),Text(l,style:const TextStyle(color:AppColors.muted,fontSize:10))]));
}
