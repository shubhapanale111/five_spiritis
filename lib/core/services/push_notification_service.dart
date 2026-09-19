import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../app.dart';
import '../cache/cache_helper.dart';
import '../cache/pref_keys.dart';
import '../constants/app_routes.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Notification payloads are displayed by Android/iOS while backgrounded.
  // Only data-only messages need a local notification here.
  if (message.notification == null) {
    await PushNotificationService.showNotification(message);
  }
}

class PushNotificationService {
  PushNotificationService._();

  static final instance = PushNotificationService._();
  static final _notifications = FlutterLocalNotificationsPlugin();
  static final _incomingController = StreamController<void>.broadcast();
  static bool _localNotificationsInitialized = false;
  static bool _pendingNavigation = false;

  static const _channel = AndroidNotificationChannel(
    'five_spirits_notifications',
    'Five Spirits notifications',
    description: 'Notifications from Five Spirits',
    importance: Importance.high,
  );

  Stream<void> get incoming => _incomingController.stream;

  static bool checkAndClearPendingNavigation() {
    if (_pendingNavigation) {
      _pendingNavigation = false;
      return true;
    }
    return false;
  }

  static void navigateToNotificationsScreen() {
    final token = CacheHelper.getString(PrefKeys.authToken);
    if (token.isEmpty) {
      _pendingNavigation = true;
      return;
    }

    final context = FiveSpiritsApp.navigatorKey.currentContext;
    if (context != null) {
      Navigator.pushNamed(context, AppRoutes.notifications);
    } else {
      _pendingNavigation = true;
    }
  }

  Future<void> initialize() async {
    await _initializeLocalNotifications();
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(_channel);
    await android?.requestNotificationsPermission();

    final ios = _notifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);

    FirebaseMessaging.onMessage.listen((message) async {
      await showNotification(message);
      _incomingController.add(null);
    });
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _incomingController.add(null);
      navigateToNotificationsScreen();
    });

    final initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _incomingController.add(null);
      _pendingNavigation = true;
    }
  }

  static Future<void> showNotification(RemoteMessage message) async {
    await _initializeLocalNotifications();
    final title =
        message.notification?.title ?? message.data['title']?.toString();
    final body =
        message.notification?.body ??
        message.data['body']?.toString() ??
        message.data['message']?.toString();
    if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
      return;
    }

    await _notifications.show(
      id: message.hashCode,
      title: title ?? 'Five Spirits',
      body: body ?? '',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'five_spirits_notifications',
          'Five Spirits notifications',
          channelDescription: 'Notifications from Five Spirits',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: message.data['route']?.toString(),
    );
  }

  static Future<void> _initializeLocalNotifications() async {
    if (_localNotificationsInitialized) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _notifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (details) {
        _incomingController.add(null);
        navigateToNotificationsScreen();
      },
    );
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(_channel);
    _localNotificationsInitialized = true;
  }

  static Future<void> dispose() async {
    await _incomingController.close();
  }
}
