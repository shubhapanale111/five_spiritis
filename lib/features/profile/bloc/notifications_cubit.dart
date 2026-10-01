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
  int _sessionGeneration = 0;

  NotificationsCubit({NotificationRepository? repository})
    : repository = repository ?? resolveNotificationRepository(),
      super(const NotificationsState()) {
    PushNotificationService.instance.incoming.listen(
      (_) => loadNotifications(),
    );
  }

  Future<void> loadNotifications() async {
    final generation = ++_sessionGeneration;
    emit(state.copyWith(loading: true));
    try {
      final notifications = await repository.getMyNotifications();
      if (generation != _sessionGeneration) return;
      emit(state.copyWith(loading: false, notifications: notifications));
    } catch (error) {
      if (generation != _sessionGeneration) return;
      emit(state.copyWith(loading: false, error: error.toString()));
    }
  }

  Future<void> refresh() => loadNotifications();

  void clearSession() {
    _sessionGeneration++;
    emit(const NotificationsState());
  }

  Future<bool> deleteNotification(String id) async {
    final generation = _sessionGeneration;
    final updated = state.notifications.where((n) => n.id != id).toList();
    emit(state.copyWith(notifications: updated));
    try {
      final success = await repository.deleteNotification(id);
      if (generation != _sessionGeneration) return false;
      if (!success) {
        await loadNotifications();
      }
      return success;
    } catch (_) {
      if (generation != _sessionGeneration) return false;
      await loadNotifications();
      return false;
    }
  }

  Future<bool> markAsRead(String id) async {
    final generation = _sessionGeneration;
    try {
      final success = await repository.markAsRead(id);
      if (generation != _sessionGeneration) return false;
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
