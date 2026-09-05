import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationBadgeCubit extends Cubit<int> {
  NotificationBadgeCubit() : super(0);

  void setCount(int count) {
    final c = count < 0 ? 0 : count;
    if (c != state) emit(c);
  }

  void markAllRead() => setCount(0);
}