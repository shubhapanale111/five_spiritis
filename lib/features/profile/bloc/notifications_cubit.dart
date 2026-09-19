import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/notification_model.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../../core/services/push_notification_service.dart';

class NotificationsState extends Equatable {
  final bool loading;
  final List<NotificationModel> notifications;
  final String? error;

  const NotificationsState({
    this.loading = false,
    this.notifications = const [],
    this.error,
  });

  NotificationsState copyWith({
    bool? loading,
    List<NotificationModel>? notifications,
    String? error,
  }) => NotificationsState(
    loading: loading ?? this.loading,
    notifications: notifications ?? this.notifications,
    error: error,
  );

  @override
  List<Object?> get props => [loading, notifications, error];
}

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationRepository repository;

  NotificationsCubit({NotificationRepository? repository})
    : repository = repository ?? resolveNotificationRepository(),
      super(const NotificationsState()) {
    PushNotificationService.instance.incoming.listen(
      (_) => loadNotifications(),
    );
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    emit(state.copyWith(loading: true));
    try {
      final notifications = await repository.getMyNotifications();
      emit(state.copyWith(loading: false, notifications: notifications));
    } catch (error) {
      emit(state.copyWith(loading: false, error: error.toString()));
    }
  }

  Future<void> refresh() => loadNotifications();

  Future<bool> deleteNotification(String id) async {
    final updated = state.notifications.where((n) => n.id != id).toList();
    emit(state.copyWith(notifications: updated));
    try {
      final success = await repository.deleteNotification(id);
      if (!success) {
        await loadNotifications();
      }
      return success;
    } catch (_) {
      await loadNotifications();
      return false;
    }
  }

  Future<bool> markAsRead(String id) async {
    try {
      final success = await repository.markAsRead(id);
      if (success) {
        final updated = state.notifications.map((n) {
          if (n.id == id) {
            return NotificationModel(
              id: n.id,
              title: n.title,
              body: n.body,
              isRead: true,
              createdAt: n.createdAt,
            );
          }
          return n;
        }).toList();
        emit(state.copyWith(notifications: updated));
      }
      return success;
    } catch (_) {
      return false;
    }
  }
}
