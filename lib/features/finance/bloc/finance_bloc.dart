import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/finance_models.dart';

/// Finance list state (simulation; [MockFinanceRepository] is the source).
class FinanceState {
  final List<FinanceRequest> requests;
  final FinanceStatus? filter;

  const FinanceState({this.requests = const [], this.filter});

  List<FinanceRequest> get visible => filter == null
      ? requests
      : requests.where((r) => r.status == filter).toList();

  FinanceState copyWith({
    List<FinanceRequest>? requests,
    FinanceStatus? Function()? filter,
  }) => FinanceState(
    requests: requests ?? this.requests,
    filter: filter != null ? filter() : this.filter,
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
  FinanceBloc({MockFinanceRepository? repo})
    : super(const FinanceState()) {
    final store = repo ?? MockFinanceRepository.instance;
    on<LoadFinance>((e, emit) => emit(state.copyWith(requests: store.all())));
    on<FinanceRefresh>(
      (e, emit) => emit(state.copyWith(requests: store.all())),
    );
    on<FinanceFilterChanged>(
      (e, emit) => emit(state.copyWith(filter: () => e.filter)),
    );
  }
}
