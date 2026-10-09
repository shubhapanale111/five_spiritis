import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/event_model.dart';
import '../../../data/repositories/event_repository.dart';

class EventsState extends Equatable {
  final bool loading;
  final List<EventModel> events;
  final String? error;

  const EventsState({this.loading = false, this.events = const [], this.error});

  List<EventModel> get todayEvents => events.where((e) => e.isToday).toList();

  List<EventModel> get upcomingEvents =>
      events.where((e) => e.isUpcoming && !e.isToday).toList();

  List<EventModel> get otherEvents =>
      events.where((e) => !e.isToday && !e.isUpcoming).toList();

  EventsState copyWith({
    bool? loading,
    List<EventModel>? events,
    String? error,
    bool clearError = false,
  }) => EventsState(
    loading: loading ?? this.loading,
    events: events ?? this.events,
    error: clearError ? null : (error ?? this.error),
  );

  @override
  List<Object?> get props => [loading, events, error];
}

class EventsCubit extends Cubit<EventsState> {
  final EventRepository repository;
  int _sessionGeneration = 0;

  EventsCubit({EventRepository? repository})
    : repository = repository ?? resolveEventRepository(),
      super(const EventsState());

  /// When [silent] is true (background refresh when returning to the Home
  /// tab) no loading state is emitted and failures leave the visible events
  /// untouched instead of clearing the list.
  Future<void> loadEvents({
    String? search,
    String? branchId,
    bool silent = false,
  }) async {
    final generation = ++_sessionGeneration;
    if (!silent) emit(state.copyWith(loading: true, clearError: true));
    try {
      final items = await repository.getEvents(
        search: search,
        branchId: branchId,
        active: true,
      );
      if (generation != _sessionGeneration) return;
      emit(state.copyWith(loading: false, events: items));
    } catch (err) {
      if (generation != _sessionGeneration) return;
      if (silent) return;
      emit(
        state.copyWith(loading: false, events: const [], error: err.toString()),
      );
    }
  }

  /// Background re-fetch for tab returns: no loading indicator, no error
  /// state — the previous list remains on screen throughout.
  Future<void> refreshSilently() => loadEvents(silent: true);

  Future<void> refresh() => loadEvents();

  void clearSession() {
    _sessionGeneration++;
    emit(const EventsState());
  }
}
