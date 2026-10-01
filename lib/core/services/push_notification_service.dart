import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../app.dart';
import '../cache/cache_helper.dart';
import '../cache/pref_keys.dart';
import '../constants/app_routes.dart';
import '../../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Notification payloads are displayed by Android/iOS while backgrounded.
  // Only data-only messages need a local notification here.
  if (message.notification == null) {
    await PushNotificationService.showNotification(message);
  }
}

class NotificationNavigationTarget {
  final String route;
  final Object? arguments;

  const NotificationNavigationTarget(this.route, {this.arguments});
}

class PushNotificationService {
  PushNotificationService._();

  static final instance = PushNotificationService._();
  static final _notifications = FlutterLocalNotificationsPlugin();
  static final _incomingController = StreamController<void>.broadcast();
  static bool _localNotificationsInitialized = false;
  static StreamSubscription<String>? _tokenRefreshSubscription;
  static bool _pendingNavigation = false;
  static Map<String, dynamic>? _pendingPayload;

  static const _channel = AndroidNotificationChannel(
    'five_spirits_notifications',
    'Five Spirits notifications',
    description: 'Notifications from Five Spirits',
    importance: Importance.high,
  );

  static const String defaultTopic = 'FIVE_SPRITS';

  static List<String> topicNamesForBranch(String branchId) {
    final branch = branchId.trim();
    return <String>{defaultTopic, if (branch.isNotEmpty) branch}.toList();
  }

  static Future<void> syncTopicSubscriptions({String? branchId}) async {
    if (CacheHelper.getString(PrefKeys.authToken).isEmpty) return;

    final branch = (branchId ?? CacheHelper.getString(PrefKeys.branchId))
        .trim();
    final previousBranch = CacheHelper.getString(
      PrefKeys.subscribedBranchId,
    ).trim();
    var success = true;

    if (previousBranch.isNotEmpty && previousBranch != branch) {
      try {
        await FirebaseMessaging.instance.unsubscribeFromTopic(previousBranch);
      } catch (_) {
        success = false;
      }
    }

    for (final topic in topicNamesForBranch(branch)) {
      try {
        await FirebaseMessaging.instance.subscribeToTopic(topic);
      } catch (_) {
        success = false;
      }
    }

    if (success) {
      await CacheHelper.setString(PrefKeys.subscribedBranchId, branch);
    }
  }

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
    final branches = {
      CacheHelper.getString(PrefKeys.subscribedBranchId).trim(),
      CacheHelper.getString(PrefKeys.branchId).trim(),
    }..remove('');
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic(defaultTopic);
    } catch (_) {}
    for (final branch in branches) {
      try {
        await FirebaseMessaging.instance.unsubscribeFromTopic(branch);
      } catch (_) {}
    }
    await _notifications.cancelAll();
  }

  static void navigateToNotificationsScreen() {
    final token = CacheHelper.getString(PrefKeys.authToken);
    if (token.isEmpty) {
      _pendingPayload = const {};
      _pendingNavigation = true;
      return;
    }

    final context = FiveSpiritsApp.navigatorKey.currentContext;
    if (context != null) {
      Navigator.pushNamed(context, AppRoutes.notifications);
    } else {
      _pendingPayload = const {};
      _pendingNavigation = true;
    }
  }

  static void handleNotificationPayload(Map<String, dynamic> data) {
    final token = CacheHelper.getString(PrefKeys.authToken);
    if (token.isEmpty) {
      _pendingPayload = data;
      _pendingNavigation = true;
      return;
    }

    final context = FiveSpiritsApp.navigatorKey.currentContext;
    if (context == null) {
      _pendingPayload = data;
      _pendingNavigation = true;
      return;
    }

    final target = navigationTargetForPayload(data);
    Navigator.pushNamed(context, target.route, arguments: target.arguments);
  }

  static NotificationNavigationTarget navigationTargetForPayload(
    Map<String, dynamic> data,
  ) {
    final event = (data['event']?.toString() ?? '').trim().toUpperCase();
    final type =
        (data['type'] ?? data['notificationType'])
            ?.toString()
            .trim()
            .toUpperCase() ??
        '';
    final requestedRoute = (data['route']?.toString() ?? '')
        .trim()
        .toLowerCase();
    final taskId = (data['taskId'] ?? data['task_id'])?.toString().trim() ?? '';
    final isTaskNotification =
        event == 'TASK_ASSIGNED' ||
        type == 'TASK_ASSIGNED' ||
        requestedRoute == AppRoutes.taskDetails.toLowerCase() ||
        requestedRoute == 'task_details' ||
        requestedRoute == 'taskdetails';

    if (isTaskNotification && taskId.isNotEmpty) {
      return NotificationNavigationTarget(
        AppRoutes.taskDetails,
        arguments: {'taskId': taskId},
      );
    }
    if (isTaskNotification) {
      return const NotificationNavigationTarget(AppRoutes.notifications);
    }

    final route =
        _notificationRoute(requestedRoute) ??
        _notificationRoute(type.toLowerCase()) ??
        _notificationRoute(event.toLowerCase());
    if (route != null) return NotificationNavigationTarget(route);
    return const NotificationNavigationTarget(AppRoutes.notifications);
  }

  static String? _notificationRoute(String route) {
    const directRoutes = {
      AppRoutes.notifications,
      AppRoutes.attendanceListing,
      AppRoutes.eventsScreen,
      AppRoutes.salaryDetails,
      AppRoutes.welfare,
      AppRoutes.leaderboard,
      AppRoutes.myRequests,
      AppRoutes.advanceSalary,
      AppRoutes.advanceLoan,
    };
    for (final directRoute in directRoutes) {
      if (route == directRoute.toLowerCase()) return directRoute;
    }
    return switch (route) {
      'notifications' => AppRoutes.notifications,
      'attendance' || 'attendance_history' => AppRoutes.attendanceListing,
      'events' || 'event' => AppRoutes.eventsScreen,
      'salary' || 'salary_details' => AppRoutes.salaryDetails,
      'welfare' => AppRoutes.welfare,
      'leaderboard' => AppRoutes.leaderboard,
      'my_requests' => AppRoutes.myRequests,
      'advance_salary' => AppRoutes.advanceSalary,
      'advance_loan' => AppRoutes.advanceLoan,
      _ => null,
    };
  }

  Future<void> initialize() async {
    await _initializeLocalNotifications();
    _tokenRefreshSubscription ??= FirebaseMessaging.instance.onTokenRefresh
        .listen((_) {
          unawaited(syncTopicSubscriptions());
        });
    unawaited(syncTopicSubscriptions());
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
      payload: jsonEncode(message.data),
    );
  }

  static Map<String, dynamic> getNotificationPayload(RemoteMessage message) {
    // Extract payload for routing from notification tap
    return message.data;
  }

  static Map<String, dynamic>? _decodeLocalPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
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
        final payload = _decodeLocalPayload(details.payload);
        if (payload == null) {
          navigateToNotificationsScreen();
        } else {
          handleNotificationPayload(payload);
        }
      },
    );
    final launchDetails = await _notifications
        .getNotificationAppLaunchDetails();
    final launchPayload = _decodeLocalPayload(
      launchDetails?.notificationResponse?.payload,
    );
    if (launchDetails?.didNotificationLaunchApp == true &&
        launchPayload != null) {
      _pendingPayload = launchPayload;
      _pendingNavigation = true;
    }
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
