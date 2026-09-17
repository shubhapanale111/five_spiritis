import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/event_model.dart';
import '../../../data/repositories/event_repository.dart';

class EventsState extends Equatable {
  final bool loading;
  final List<EventModel> events;
  final String? error;

  const EventsState({
    this.loading = false,
    this.events = const [],
    this.error,
  });

  List<EventModel> get todayEvents =>
      events.where((e) => e.isToday).toList();

  List<EventModel> get upcomingEvents =>
      events.where((e) => e.isUpcoming && !e.isToday).toList();

  List<EventModel> get otherEvents =>
      events.where((e) => !e.isToday && !e.isUpcoming).toList();

  EventsState copyWith({
    bool? loading,
    List<EventModel>? events,
    String? error,
    bool clearError = false,
  }) =>
      EventsState(
        loading: loading ?? this.loading,
        events: events ?? this.events,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [loading, events, error];
}

class EventsCubit extends Cubit<EventsState> {
  final EventRepository repository;

  static const List<EventModel> fallbackEvents = [
    EventModel(
      id: 'mock-1',
      title: 'Work Anniversary - Ramesh Singh completed 2 years with the company.',
      description: 'Congratulations Ramesh Singh on completing 2 successful years with Five Spirits!',
      eventDate: '2026-09-17',
      eventTime: 'All Day',
      eventType: 'Anniversary',
    ),
    EventModel(
      id: 'mock-2',
      title: 'Birthday - Avinash T - Happy Birthday!',
      description: 'Wishing Avinash a very Happy Birthday! Best wishes from the Five Spirits team.',
      eventDate: '2026-09-18',
      eventTime: 'All Day',
      eventType: 'Birthday',
    ),
    EventModel(
      id: 'mock-3',
      title: 'Work Anniversary - Priya Sharma completed 5 years with the company.',
      description: 'Celebrating 5 wonderful years with Priya Sharma. Thank you for your leadership!',
      eventDate: '2026-09-20',
      eventTime: 'All Day',
      eventType: 'Anniversary',
    ),
  ];

  EventsCubit({EventRepository? repository})
      : repository = repository ?? resolveEventRepository(),
        super(const EventsState());

  Future<void> loadEvents({String? search, String? branchId}) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final items = await repository.getEvents(
        search: search,
        branchId: branchId,
        active: true,
      );
      if (items.isEmpty) {
        emit(state.copyWith(loading: false, events: fallbackEvents));
      } else {
        emit(state.copyWith(loading: false, events: items));
      }
    } catch (err) {
      emit(state.copyWith(
        loading: false,
        events: fallbackEvents,
        error: err.toString(),
      ));
    }
  }

  Future<void> refresh() => loadEvents();
}
