import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/cache/cache_helper.dart';
import '../../../core/cache/pref_keys.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/services/device_descriptor.dart';
import '../../../core/services/push_notification_service.dart';
import '../../../data/repositories/auth_repository.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class MobileSubmitted extends AuthEvent {
  final String mobileNumber;
  const MobileSubmitted(this.mobileNumber);
  @override
  List<Object?> get props => [mobileNumber];
}

class ResendOtp extends AuthEvent {
  final String mobileNumber;
  const ResendOtp(this.mobileNumber);
  @override
  List<Object?> get props => [mobileNumber];
}

class OtpVerified extends AuthEvent {
  final String mobileNumber;
  final String code;
  const OtpVerified(this.mobileNumber, this.code);
  @override
  List<Object?> get props => [mobileNumber, code];
}

class PinCreated extends AuthEvent {
  final String pin;
  const PinCreated(this.pin);
  @override
  List<Object?> get props => [pin];
}

class PinEntered extends AuthEvent {
  final String pin;
  const PinEntered(this.pin);
  @override
  List<Object?> get props => [pin];
}

class PinChanged extends AuthEvent {
  final String currentPin;
  final String newPin;
  const PinChanged(this.currentPin, this.newPin);
  @override
  List<Object?> get props => [currentPin, newPin];
}

class AuthReset extends AuthEvent {}

class AuthClearError extends AuthEvent {}

class AuthState extends Equatable {
  final bool loading;
  final String? error;
  final bool otpSent;
  final bool otpVerified;
  final bool isPinSet;
  final bool pinCreated;
  final bool authenticated;
  final bool pinChanged;
  final String mobileNumber;

  const AuthState({
    this.loading = false,
    this.error,
    this.otpSent = false,
    this.otpVerified = false,
    this.isPinSet = false,
    this.pinCreated = false,
    this.authenticated = false,
    this.pinChanged = false,
    this.mobileNumber = '',
  });

  AuthState copyWith({
    bool? loading,
    String? error,
    bool clearError = false,
    bool? otpSent,
    bool? otpVerified,
    bool? isPinSet,
    bool? pinCreated,
    bool? authenticated,
    bool? pinChanged,
    String? mobileNumber,
  }) => AuthState(
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    otpSent: otpSent ?? this.otpSent,
    otpVerified: otpVerified ?? this.otpVerified,
    isPinSet: isPinSet ?? this.isPinSet,
    pinCreated: pinCreated ?? this.pinCreated,
    authenticated: authenticated ?? this.authenticated,
    pinChanged: pinChanged ?? this.pinChanged,
    mobileNumber: mobileNumber ?? this.mobileNumber,
  );

  @override
  List<Object?> get props => [
    loading,
    error,
    otpSent,
    otpVerified,
    isPinSet,
    pinCreated,
    authenticated,
    pinChanged,
    mobileNumber,
  ];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;
  int _otpAttempts = 0;

  AuthBloc({AuthRepository? repository})
    : _repository = repository ?? resolveAuthRepository(),
      super(const AuthState()) {
    on<MobileSubmitted>(_onMobile);
    on<ResendOtp>(_onResend);
    on<OtpVerified>(_onOtp);
    on<PinCreated>(_onCreatePin);
    on<PinEntered>(_onEnterPin);
    on<PinChanged>(_onChangePin);
    on<AuthReset>((e, emit) => emit(const AuthState()));
    on<AuthClearError>((e, emit) => emit(state.copyWith(clearError: true)));
  }

  Future<void> _onMobile(MobileSubmitted e, Emitter<AuthState> emit) async {
    emit(state.copyWith(loading: true, clearError: true));
    if (e.mobileNumber.length != 10) {
      emit(state.copyWith(loading: false, error: 'Enter 10-digit mobile'));
      return;
    }
    try {
      final deviceId = await CacheHelper.getOrCreateDeviceId();
      final info = await DeviceDescriptor.instance.current();
      await _repository.sendOtp(
        mobileNumber: e.mobileNumber,
        deviceId: deviceId,
        deviceInfo: info.toPayload(),
      );
      emit(
        state.copyWith(
          loading: false,
          clearError: true,
          otpSent: true,
          mobileNumber: e.mobileNumber,
        ),
      );
    } catch (err) {
      emit(state.copyWith(loading: false, error: mapError(err)));
    }
  }

  Future<void> _onResend(ResendOtp e, Emitter<AuthState> emit) async {
    try {
      final deviceId = await CacheHelper.getOrCreateDeviceId();
      final info = await DeviceDescriptor.instance.current();
      await _repository.sendOtp(
        mobileNumber: e.mobileNumber,
        deviceId: deviceId,
        deviceInfo: info.toPayload(),
      );
      emit(state.copyWith(clearError: true));
    } catch (err) {
      emit(state.copyWith(error: mapError(err)));
    }
  }

  Future<void> _onOtp(OtpVerified e, Emitter<AuthState> emit) async {
    _otpAttempts++;
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final deviceId = await CacheHelper.getOrCreateDeviceId();
      final info = await DeviceDescriptor.instance.current();
      final resp = await _repository.verifyOtp(
        mobileNumber: e.mobileNumber,
        code: e.code,
        deviceId: deviceId,
        deviceInfo: info.toPayload(),
      );
      _otpAttempts = 0;
      await CacheHelper.setString(PrefKeys.authToken, resp.accessToken);
      await CacheHelper.setString(PrefKeys.mobileNumber, e.mobileNumber);
      await CacheHelper.setString(
        PrefKeys.branchId,
        resp.user.assignedBranchId.trim(),
      );
      unawaited(_updateFcmToken());
      emit(
        state.copyWith(
          loading: false,
          clearError: true,
          otpVerified: true,
          isPinSet: resp.user.pinConfigured,
          mobileNumber: e.mobileNumber,
        ),
      );
    } catch (err) {
      emit(
        state.copyWith(
          loading: false,
          error: _otpAttempts >= 3
              ? 'Too many attempts, try later'
              : mapError(err),
        ),
      );
    }
  }

  Future<void> _onCreatePin(PinCreated e, Emitter<AuthState> emit) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      await _repository.createPin(e.pin);
      emit(state.copyWith(loading: false, clearError: true, pinCreated: true));
    } catch (err) {
      emit(state.copyWith(loading: false, error: mapError(err)));
    }
  }

  Future<void> _onEnterPin(PinEntered e, Emitter<AuthState> emit) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final info = await DeviceDescriptor.instance.current();
      await _repository.verifyPin(e.pin, deviceInfo: info.toPayload());
      await CacheHelper.setBool(PrefKeys.pinVerified, true);
      unawaited(_updateFcmToken());
      emit(
        state.copyWith(loading: false, clearError: true, authenticated: true),
      );
    } catch (err) {
      emit(state.copyWith(loading: false, error: mapError(err)));
    }
  }

  Future<void> _onChangePin(PinChanged e, Emitter<AuthState> emit) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      await _repository.changePin(currentPin: e.currentPin, newPin: e.newPin);
      emit(state.copyWith(loading: false, clearError: true, pinChanged: true));
    } catch (err) {
      emit(state.copyWith(loading: false, error: mapError(err)));
    }
  }

  /// Notification registration is best-effort and must never block login.
  Future<void> _updateFcmToken() async {
    unawaited(PushNotificationService.syncTopicSubscriptions());
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null && fcmToken.isNotEmpty) {
        await _repository.updateFcmToken(fcmToken);
      }
    } catch (_) {
      // The user can still sign in if Firebase is unavailable or unconfigured.
    }
  }
}
