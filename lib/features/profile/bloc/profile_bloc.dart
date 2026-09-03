import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/user_profile_model.dart';
import '../../../data/repositories/mock_user_repository.dart';

// Events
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

// State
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
  ProfileBloc()
      : super(ProfileState(profile: MockUserRepository.instance.getProfile())) {
    on<LoadProfile>(_onLoad);
    on<UpdatePhoto>((e, emit) => emit(state.copyWith(photoBytes: e.bytes, error: null)));
  }

  Future<void> _onLoad(LoadProfile e, Emitter<ProfileState> emit) async {
    emit(state.copyWith(loading: true, error: null));
    await Future.delayed(const Duration(milliseconds: 300));
    final profile = MockUserRepository.instance.getProfile();
    emit(state.copyWith(loading: false, profile: profile));
  }
}
