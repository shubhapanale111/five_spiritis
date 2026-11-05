import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app.dart';
import 'core/cache/cache_helper.dart';
import 'core/network/connectivity_service.dart';
import 'core/services/push_notification_service.dart';
import 'features/nfc_inventory/services/nfc_auto_launcher.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize timezone data once at app startup
  tz.initializeTimeZones();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await CacheHelper.init();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await PushNotificationService.instance.initialize();
  await ConnectivityService.instance.init();
  await NfcAutoLauncher.initialize();
  runApp(const FiveSpiritsApp());
}
