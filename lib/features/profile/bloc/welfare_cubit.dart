import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../../../data/models/welfare_model.dart';
import '../../../data/repositories/welfare_repository.dart';

class WelfareState extends Equatable {
  final bool loading;
  final List<WelfareModel> items;
  final String? error;

  const WelfareState({
    this.loading = false,
    this.items = const [],
    this.error,
  });

  WelfareState copyWith({
    bool? loading,
    List<WelfareModel>? items,
    String? error,
    bool clearError = false,
  }) =>
      WelfareState(
        loading: loading ?? this.loading,
        items: items ?? this.items,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [loading, items, error];
}

class WelfareCubit extends Cubit<WelfareState> {
  final WelfareRepository repository;

  WelfareCubit({WelfareRepository? repository})
      : repository = repository ?? resolveWelfareRepository(),
        super(const WelfareState());

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final items = await repository.getWelfares();
      emit(state.copyWith(loading: false, items: items));
    } catch (err) {
      emit(state.copyWith(
        loading: false,
        items: const [],
        error: mapError(err, fallback: 'Failed to load welfares'),
      ));
    }
  }

  Future<void> refresh() => load();
}
