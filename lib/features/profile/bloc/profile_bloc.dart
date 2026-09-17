import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/user_profile_model.dart';
import '../../../data/repositories/mock_user_repository.dart';
import '../../../data/repositories/user_repository.dart';

abstract class ProfileEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadProfile extends ProfileEvent {}
class UpdatePhoto extends ProfileEvent {
  final Uint8List bytes;
  UpdatePhoto(this.bytes);
  @override
  List<Object?> get props => [bytes];
}
class SaveProfile extends ProfileEvent {
  final Map<String, dynamic> data;
  SaveProfile(this.data);
  @override
  List<Object?> get props => [data];
}

class ProfileState extends Equatable {
  final bool loading;
  final UserProfileModel profile;
  final Uint8List? photoBytes;
  final String? error;
  const ProfileState({
    this.loading = true,
    required this.profile,
    this.photoBytes,
    this.error,
  });

  ProfileState copyWith({
    bool? loading,
    UserProfileModel? profile,
    Uint8List? photoBytes,
    bool clearPhoto = false,
    String? error,
    bool clearError = false,
  }) =>
      ProfileState(
        loading: loading ?? this.loading,
        profile: profile ?? this.profile,
        photoBytes: clearPhoto ? null : (photoBytes ?? this.photoBytes),
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [loading, profile, photoBytes, error];
}

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final UserRepository repository;

  ProfileBloc({UserRepository? repository})
      : repository = repository ?? resolveUserRepository(),
        super(ProfileState(profile: MockUserRepository.instance.getProfile())) {
    on<LoadProfile>(_onLoad);
    on<UpdatePhoto>((e, emit) => emit(state.copyWith(photoBytes: e.bytes, error: null)));
    on<SaveProfile>(_onSave);
  }

  Future<void> _onLoad(LoadProfile e, Emitter<ProfileState> emit) async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final profile = await repository.getProfile();
      emit(state.copyWith(loading: false, profile: profile));
    } catch (_) {
      final fallback = MockUserRepository.instance.getProfile();
      emit(state.copyWith(loading: false, profile: fallback));
    }
  }

  Future<void> _onSave(SaveProfile e, Emitter<ProfileState> emit) async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final updated = await repository.updateProfile(e.data);
      emit(state.copyWith(loading: false, profile: updated));
    } catch (err) {
      emit(state.copyWith(loading: false, error: err.toString()));
    }
  }
}
