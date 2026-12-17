import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';
import '../config/app_config.dart';

/// Optional FCM registration. The app remains usable when an organisation has
/// not supplied Firebase project configuration; no fabricated credentials.
class PushRegistrationService{
  PushRegistrationService._();
  static const _storage=FlutterSecureStorage();
  static const _deviceKey='aurqythguard_push_device_id';
  static final _local=FlutterLocalNotificationsPlugin();
  static StreamSubscription<String>? _tokenSubscription;
  static StreamSubscription<RemoteMessage>? _messageSubscription;

  static bool get configured=>!AppConfig.demoMode&&AppConfig.firebaseApiKey.isNotEmpty&&
    AppConfig.firebaseAppId.isNotEmpty&&AppConfig.firebaseMessagingSenderId.isNotEmpty&&AppConfig.firebaseProjectId.isNotEmpty;

  static Future<void> register(Dio dio) async{
    if(!configured||(!Platform.isAndroid&&!Platform.isIOS))return;
    try{
      final preferences=await dio.get('/privacy/me');
      if(preferences.data is Map && (preferences.data as Map)['pushNotifications']==false){await unregister(dio);return;}
      if(Firebase.apps.isEmpty){
        await Firebase.initializeApp(options:FirebaseOptions(
          apiKey:AppConfig.firebaseApiKey,
          appId:AppConfig.firebaseAppId,
          messagingSenderId:AppConfig.firebaseMessagingSenderId,
          projectId:AppConfig.firebaseProjectId,
          iosBundleId:AppConfig.firebaseIosBundleId.isEmpty?null:AppConfig.firebaseIosBundleId,
        ));
      }
      final messaging=FirebaseMessaging.instance;
      final permission=await messaging.requestPermission(alert:true,badge:true,sound:true,provisional:false);
      if(permission.authorizationStatus==AuthorizationStatus.denied)return;
      await _initializeLocalNotifications();
      final token=await messaging.getToken();
      if(token!=null&&token.isNotEmpty)await _registerToken(dio,token);
      _tokenSubscription??=messaging.onTokenRefresh.listen((value){unawaited(_registerToken(dio,value).catchError((_){}));});
      _messageSubscription??=FirebaseMessaging.onMessage.listen((message){unawaited(_showForeground(message).catchError((_){}));});
    }catch(_){
      // Missing APNs/FCM project setup must not block employee sign-in.
    }
  }

  static Future<void> _initializeLocalNotifications() async{
    const settings=InitializationSettings(
      android:AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS:DarwinInitializationSettings(),
    );
    await _local.initialize(settings);
    final android=_local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(const AndroidNotificationChannel(
      'aurqythguard_alerts','AurqythGuard alerts',
      description:'Operational employee notifications',importance:Importance.high));
  }

  static Future<String> _deviceId() async{
    final existing=await _storage.read(key:_deviceKey);
    if(existing!=null&&existing.isNotEmpty)return existing;
    final created=const Uuid().v4();
    await _storage.write(key:_deviceKey,value:created);
    return created;
  }

  static Future<void> _registerToken(Dio dio,String token) async{
    final platform=Platform.isIOS?'ios':'android';
    await dio.post('/devices/push-token',data:{
      'deviceId':await _deviceId(),'platform':platform,'token':token,
    });
  }

  static Future<void> _showForeground(RemoteMessage message) async{
    final title=message.notification?.title;
    final body=message.notification?.body;
    if(title==null&&body==null)return;
    const details=NotificationDetails(
      android:AndroidNotificationDetails('aurqythguard_alerts','AurqythGuard alerts',
        channelDescription:'Operational employee notifications',
        importance:Importance.high,priority:Priority.high),
      iOS:DarwinNotificationDetails(),
    );
    await _local.show((message.messageId??DateTime.now().microsecondsSinceEpoch.toString()).hashCode.abs(),
      title,body,details);
  }

  static Future<void> unregister(Dio dio) async{
    final deviceId=await _storage.read(key:_deviceKey);
    if(deviceId==null||deviceId.isEmpty)return;
    try{await dio.delete('/devices/push-token/me/$deviceId');}catch(_){}
    await _tokenSubscription?.cancel();_tokenSubscription=null;
    await _messageSubscription?.cancel();_messageSubscription=null;
    try{await FirebaseMessaging.instance.deleteToken();}catch(_){}
  }
}
