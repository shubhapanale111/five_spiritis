import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/announcement_model.dart';
import '../../../data/repositories/announcement_repository.dart';

class AnnouncementsState extends Equatable {
  final bool loading;
  final List<AnnouncementModel> announcements;
  final String? error;

  const AnnouncementsState({
    this.loading = false,
    this.announcements = const [],
    this.error,
  });

  AnnouncementModel? get latestAnnouncement =>
      announcements.isNotEmpty ? announcements.first : null;

  AnnouncementsState copyWith({
    bool? loading,
    List<AnnouncementModel>? announcements,
    String? error,
    bool clearError = false,
  }) => AnnouncementsState(
    loading: loading ?? this.loading,
    announcements: announcements ?? this.announcements,
    error: clearError ? null : (error ?? this.error),
  );

  @override
  List<Object?> get props => [loading, announcements, error];
}

class AnnouncementsCubit extends Cubit<AnnouncementsState> {
  final AnnouncementRepository repository;
  int _sessionGeneration = 0;

  AnnouncementsCubit({AnnouncementRepository? repository})
    : repository = repository ?? resolveAnnouncementRepository(),
      super(const AnnouncementsState());

  Future<void> loadAnnouncements({String? search, String? branchId}) async {
    final generation = ++_sessionGeneration;
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final items = await repository.getAnnouncements(
        search: search,
        branchId: branchId,
        active: true,
      );
      if (generation != _sessionGeneration) return;
      emit(state.copyWith(loading: false, announcements: items));
    } catch (err) {
      if (generation != _sessionGeneration) return;
      emit(
        state.copyWith(
          loading: false,
          announcements: const [],
          error: err.toString(),
        ),
      );
    }
  }

  Future<void> refresh() => loadAnnouncements();

  void clearSession() {
    _sessionGeneration++;
    emit(const AnnouncementsState());
  }
}
