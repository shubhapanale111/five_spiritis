import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

  DashboardCubit({DashboardRepository? repository})
    : repository = repository ?? resolveDashboardRepository(),
      super(const DashboardState()) {
    load();
  }

  Future<void> load() async {
    emit(state.copyWith(loading: true));
    try {
      emit(
        state.copyWith(
          loading: false,
          dashboard: await repository.getDashboard(),
        ),
      );
    } catch (error) {
      emit(state.copyWith(loading: false, error: error.toString()));
    }
  }
}
