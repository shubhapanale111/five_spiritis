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
  static Map<String, dynamic>? _pendingPayload;

  static const _channel = AndroidNotificationChannel(
    'five_spirits_notifications',
    'Five Spirits notifications',
    description: 'Notifications from Five Spirits',
    importance: Importance.high,
  );

  Stream<void> get incoming => _incomingController.stream;

  static Map<String, dynamic>? checkAndClearPendingNavigation() {
    if (_pendingNavigation) {
      _pendingNavigation = false;
      final payload = _pendingPayload;
      _pendingPayload = null;
      return payload;
    }
    return null;
  }

  static Future<void> clearSessionData() async {
    _pendingNavigation = false;
    _pendingPayload = null;
    await _notifications.cancelAll();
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

  static void handleNotificationPayload(Map<String, dynamic> data) {
    final token = CacheHelper.getString(PrefKeys.authToken);
    if (token.isEmpty) {
      _pendingNavigation = true;
      return;
    }

    final context = FiveSpiritsApp.navigatorKey.currentContext;
    if (context == null) {
      _pendingNavigation = true;
      return;
    }

    // Check for task assignment notification
    final eventType = data['event']?.toString() ?? '';
    final notificationType = data['type']?.toString() ?? '';

    if (eventType == 'task_assigned' || notificationType == 'TASK_ASSIGNED') {
      final taskId = data['taskId']?.toString();
      if (taskId != null && taskId.isNotEmpty) {
        Navigator.pushNamed(
          context,
          AppRoutes.taskDetails,
          arguments: {'taskId': taskId},
        );
        return;
      }
    }

    // Default: navigate to notifications screen
    navigateToNotificationsScreen();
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
      handleNotificationPayload(message.data);
    });

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _incomingController.add(null);
      _pendingPayload = initialMessage.data;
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

  static Map<String, dynamic> getNotificationPayload(RemoteMessage message) {
    // Extract payload for routing from notification tap
    return message.data;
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
        // Default to notifications screen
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
