import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app.dart';
import '../../../core/blocs/notification_badge_cubit.dart';
import '../../../data/models/dashboard_model.dart';
import '../../../data/repositories/dashboard_repository.dart';

class DashboardState extends Equatable {
  final bool loading;
  final DashboardModel? dashboard;
  final String? error;

  const DashboardState({this.loading = true, this.dashboard, this.error});

  DashboardState copyWith({
    bool? loading,
    DashboardModel? dashboard,
    String? error,
  }) => DashboardState(
    loading: loading ?? this.loading,
    dashboard: dashboard ?? this.dashboard,
    error: error,
  );

  @override
  List<Object?> get props => [loading, dashboard, error];
}

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRepository repository;
  int _sessionGeneration = 0;

  DashboardCubit({DashboardRepository? repository})
    : repository = repository ?? resolveDashboardRepository(),
      super(const DashboardState());

  Future<void> load() async {
    final generation = ++_sessionGeneration;
    emit(state.copyWith(loading: true));
    try {
      final dashboard = await repository.getDashboard();
      if (generation != _sessionGeneration) return;

      final context = FiveSpiritsApp.navigatorKey.currentContext;
      if (context != null && context.mounted) {
        context.read<NotificationBadgeCubit>().setCount(
          dashboard.notificationCount,
        );
      }

      emit(state.copyWith(loading: false, dashboard: dashboard));
    } catch (error) {
      if (generation != _sessionGeneration) return;
      emit(state.copyWith(loading: false, error: error.toString()));
    }
  }

  void clearSession() {
    _sessionGeneration++;
    emit(const DashboardState(loading: false));
  }
}
