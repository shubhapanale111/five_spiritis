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
  }) =>
      AnnouncementsState(
        loading: loading ?? this.loading,
        announcements: announcements ?? this.announcements,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [loading, announcements, error];
}

class AnnouncementsCubit extends Cubit<AnnouncementsState> {
  final AnnouncementRepository repository;

  static const List<AnnouncementModel> fallbackAnnouncements = [
    AnnouncementModel(
      id: 'mock-1',
      title: 'New spirits catalogs are now updated. Check pricing lists before logging orders.',
      description:
          'All store inventory lists and unit prices have been refreshed for this quarter. Please ensure you sync your offline catalogs before confirming orders.',
      priority: 'High',
    ),
    AnnouncementModel(
      id: 'mock-2',
      title: 'Updated Store Geofence & Check-In Protocol',
      description:
          'Please ensure location permissions are enabled for seamless daily check-in and checkout tracking.',
      priority: 'Normal',
    ),
  ];

  AnnouncementsCubit({AnnouncementRepository? repository})
      : repository = repository ?? resolveAnnouncementRepository(),
        super(const AnnouncementsState());

  Future<void> loadAnnouncements({String? search, String? branchId}) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final items = await repository.getAnnouncements(
        search: search,
        branchId: branchId,
        active: true,
      );
      if (items.isEmpty) {
        emit(state.copyWith(
          loading: false,
          announcements: fallbackAnnouncements,
        ));
      } else {
        emit(state.copyWith(loading: false, announcements: items));
      }
    } catch (err) {
      emit(state.copyWith(
        loading: false,
        announcements: fallbackAnnouncements,
        error: err.toString(),
      ));
    }
  }

  Future<void> refresh() => loadAnnouncements();
}
