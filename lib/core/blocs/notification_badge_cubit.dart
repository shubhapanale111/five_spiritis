import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/push_notification_service.dart';

class NotificationBadgeCubit extends Cubit<int> {
  NotificationBadgeCubit() : super(0) {
    _subscription = PushNotificationService.instance.incoming.listen(
      (_) => setCount(state + 1),
    );
  }

  late final StreamSubscription<void> _subscription;

  void setCount(int count) {
    final c = count < 0 ? 0 : count;
    if (c != state) emit(c);
  }

  void markAllRead() => setCount(0);

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
