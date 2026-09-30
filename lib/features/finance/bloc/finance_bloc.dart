import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/finance_repository.dart';
import '../../../core/network/api_exception.dart';
import '../models/finance_models.dart';

/// Finance list state backed by the salary-request API.
class FinanceState {
  final List<FinanceRequest> requests;
  final FinanceStatus? filter;
  final bool loading;
  final String? error;

  const FinanceState({
    this.requests = const [],
    this.filter,
    this.loading = false,
    this.error,
  });

  List<FinanceRequest> get visible => filter == null
      ? requests
      : requests.where((r) => r.status == filter).toList();

  FinanceState copyWith({
    List<FinanceRequest>? requests,
    FinanceStatus? Function()? filter,
    bool? loading,
    String? Function()? error,
  }) => FinanceState(
    requests: requests ?? this.requests,
    filter: filter != null ? filter() : this.filter,
    loading: loading ?? this.loading,
    error: error != null ? error() : this.error,
  );
}

abstract class FinanceEvent {}

class LoadFinance extends FinanceEvent {}

class FinanceFilterChanged extends FinanceEvent {
  final FinanceStatus? filter;
  FinanceFilterChanged(this.filter);
}

class FinanceRefresh extends FinanceEvent {}

class FinanceBloc extends Bloc<FinanceEvent, FinanceState> {
  final FinanceRepository repository;

  FinanceBloc({FinanceRepository? repository})
    : repository = repository ?? resolveFinanceRepository(),
      super(const FinanceState()) {
    on<LoadFinance>((e, emit) => _load(emit));
    on<FinanceRefresh>((e, emit) => _load(emit));
    on<FinanceFilterChanged>(
      (e, emit) => emit(state.copyWith(filter: () => e.filter)),
    );
  }

  Future<void> _load(Emitter<FinanceState> emit) async {
    emit(state.copyWith(loading: true, error: () => null));
    try {
      final items = await repository.getMyRequests();
      emit(state.copyWith(requests: items, loading: false));
    } catch (err) {
      emit(state.copyWith(
        loading: false,
        error: () => mapError(err, fallback: 'Failed to load requests'),
      ));
    }
  }
}