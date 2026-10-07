import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/blocs/notification_badge_cubit.dart';
import '../../core/cache/cache_helper.dart';
import '../../core/config/app_config.dart';
import '../../core/services/live_location_service.dart';
import '../../core/services/push_notification_service.dart';
import '../../core/utils/attendance_store.dart';
import '../../features/dashboard/bloc/dashboard_cubit.dart';
import '../../features/profile/bloc/announcements_cubit.dart';
import '../../features/profile/bloc/events_cubit.dart';
import '../../features/profile/bloc/notifications_cubit.dart';
import '../../features/profile/bloc/profile_bloc.dart';
import '../../features/sales/bloc/sale_cart_bloc.dart';
import '../../features/sales/models/mock_catalog.dart';
import '../../features/tasks/data/mock_tasks.dart';

abstract final class LocalSessionManager {
  static Future<void> clear(BuildContext? context) async {
    ProfileBloc? profileBloc;
    DashboardCubit? dashboardCubit;
    EventsCubit? eventsCubit;
    AnnouncementsCubit? announcementsCubit;
    NotificationsCubit? notificationsCubit;
    NotificationBadgeCubit? notificationBadgeCubit;
    SaleCartBloc? saleCartBloc;
    String? photoUrl;

    if (context != null && context.mounted) {
      profileBloc = context.read<ProfileBloc>();
      dashboardCubit = context.read<DashboardCubit>();
      eventsCubit = context.read<EventsCubit>();
      announcementsCubit = context.read<AnnouncementsCubit>();
      notificationsCubit = context.read<NotificationsCubit>();
      notificationBadgeCubit = context.read<NotificationBadgeCubit>();
      saleCartBloc = context.read<SaleCartBloc>();
      photoUrl = profileBloc.state.profile?.photoUrl;
    }

    profileBloc?.add(ClearProfileSession());
    dashboardCubit?.clearSession();
    eventsCubit?.clearSession();
    announcementsCubit?.clearSession();
    notificationsCubit?.clearSession();
    notificationBadgeCubit?.markAllRead();
    saleCartBloc?.add(ClearCart());

    // Live-location tracking must never outlive its session.
    unawaited(LiveLocationService.instance.stop());
    AttendanceStore.clear();
    MockCatalog.instance.extraTodaySales.clear();
    MockTasks.instance.clearSession();

    // FCM topic cleanups and image-cache evictions are background best-effort
    // work — they must not block logout / session-expiry navigation.
    unawaited(
      PushNotificationService.clearSessionData().catchError((_) {}),
    );
    try {
      await CacheHelper.clear();
    } catch (_) {}
    if (photoUrl != null && photoUrl.isNotEmpty) {
      try {
        unawaited(
          CachedNetworkImage.evictFromCache(photoUrl).catchError((_) => false),
        );
        final fullUrl = AppConfig.fullUrl(photoUrl);
        if (fullUrl != photoUrl) {
          unawaited(
            CachedNetworkImage.evictFromCache(fullUrl).catchError(
              (_) => false,
            ),
          );
        }
      } catch (_) {}
    }
  }
}