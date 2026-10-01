import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../../../data/models/user_profile_model.dart';
import '../../../data/repositories/user_repository.dart';

abstract class ProfileEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadProfile extends ProfileEvent {}

class ClearProfileSession extends ProfileEvent {}

class UpdatePhoto extends ProfileEvent {
  final Uint8List bytes;
  final String filePath;
  UpdatePhoto(this.bytes, this.filePath);
  @override
  List<Object?> get props => [bytes, filePath];
}

class SaveProfile extends ProfileEvent {
  final Map<String, dynamic> data;
  SaveProfile(this.data);
  @override
  List<Object?> get props => [data];
}

class ProfileState extends Equatable {
  final bool loading;
  final UserProfileModel? profile;
  final Uint8List? photoBytes;
  final String? photoUrl;
  final String? photoFileId;
  final String? error;
  final bool saved;
  const ProfileState({
    this.loading = true,
    this.profile,
    this.photoBytes,
    this.photoUrl,
    this.photoFileId,
    this.error,
    this.saved = false,
  });

  ProfileState copyWith({
    bool? loading,
    UserProfileModel? profile,
    Uint8List? photoBytes,
    String? photoUrl,
    String? photoFileId,
    bool clearPhoto = false,
    String? error,
    bool clearError = false,
    bool? saved,
  }) => ProfileState(
    loading: loading ?? this.loading,
    profile: profile ?? this.profile,
    photoBytes: clearPhoto ? null : (photoBytes ?? this.photoBytes),
    photoUrl: photoUrl ?? this.photoUrl,
    photoFileId: photoFileId ?? this.photoFileId,
    error: clearError ? null : (error ?? this.error),
    saved: saved ?? false,
  );

  @override
  List<Object?> get props => [
    loading,
    profile,
    photoBytes,
    photoUrl,
    photoFileId,
    error,
    saved,
  ];
}

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final UserRepository repository;
  int _sessionGeneration = 0;

  ProfileBloc({UserRepository? repository})
    : repository = repository ?? resolveUserRepository(),
      super(const ProfileState(loading: true)) {
    on<LoadProfile>(_onLoad);
    on<ClearProfileSession>(_onClearSession);
    on<UpdatePhoto>(_onPhotoUpdate);
    on<SaveProfile>(_onSave);
  }

  Future<void> _onLoad(LoadProfile e, Emitter<ProfileState> emit) async {
    final generation = ++_sessionGeneration;
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final profile = await repository.getProfile();
      if (generation != _sessionGeneration) return;
      emit(state.copyWith(loading: false, profile: profile, saved: false));
    } catch (err) {
      if (generation != _sessionGeneration) return;
      emit(state.copyWith(loading: false, error: mapError(err)));
    }
  }

  void _onClearSession(ClearProfileSession event, Emitter<ProfileState> emit) {
    _sessionGeneration++;
    emit(const ProfileState(loading: false));
  }

  Future<void> _onPhotoUpdate(UpdatePhoto e, Emitter<ProfileState> emit) async {
    final generation = _sessionGeneration;
    emit(
      state.copyWith(
        photoBytes: e.bytes,
        loading: true,
        clearError: true,
        saved: false,
      ),
    );
    try {
      final uploaded = await repository.uploadProfilePhoto(e.filePath);
      if (generation != _sessionGeneration) return;
      emit(
        state.copyWith(
          loading: false,
          photoUrl: uploaded['url'],
          photoFileId: uploaded['fileId'],
          saved: false,
        ),
      );
    } catch (err) {
      if (generation != _sessionGeneration) return;
      emit(state.copyWith(loading: false, error: mapError(err)));
    }
  }

  Future<void> _onSave(SaveProfile e, Emitter<ProfileState> emit) async {
    final generation = _sessionGeneration;
    emit(state.copyWith(loading: true, clearError: true, saved: false));
    try {
      final updated = await repository.updateProfile(e.data);
      if (generation != _sessionGeneration) return;
      emit(state.copyWith(loading: false, profile: updated, saved: true));
    } catch (err) {
      if (generation != _sessionGeneration) return;
      emit(state.copyWith(loading: false, error: mapError(err)));
    }
  }
}
