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

  /// When [silent] is true (background refresh when returning to the Home
  /// tab) no loading state is emitted and failures leave the visible
  /// announcements untouched instead of clearing the list.
  Future<void> loadAnnouncements({
    String? search,
    String? branchId,
    bool silent = false,
  }) async {
    final generation = ++_sessionGeneration;
    if (!silent) emit(state.copyWith(loading: true, clearError: true));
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
      if (silent) return;
      emit(
        state.copyWith(
          loading: false,
          announcements: const [],
          error: err.toString(),
        ),
      );
    }
  }

  /// Background re-fetch for tab returns: no loading indicator, no error
  /// state — the previous list remains on screen throughout.
  Future<void> refreshSilently() => loadAnnouncements(silent: true);

  Future<void> refresh() => loadAnnouncements();

  void clearSession() {
    _sessionGeneration++;
    emit(const AnnouncementsState());
  }
}
