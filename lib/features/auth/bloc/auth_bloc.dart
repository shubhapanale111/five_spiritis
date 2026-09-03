import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

// Events
abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}
class MobileSubmitted extends AuthEvent {
  final String mobile;
  MobileSubmitted(this.mobile);
}
class OtpVerified extends AuthEvent {
  final String code;
  OtpVerified(this.code);
}
class PinCreated extends AuthEvent {
  final String pin;
  PinCreated(this.pin);
}
class PinEntered extends AuthEvent {
  final String pin;
  PinEntered(this.pin);
}
class PinChanged extends AuthEvent {
  final String currentPin;
  final String newPin;
  PinChanged(this.currentPin, this.newPin);
}
class AuthReset extends AuthEvent {}
class AuthClearError extends AuthEvent {}

// States
class AuthState extends Equatable {
  final bool loading;
  final String? error;
  final bool otpSent;
  final bool pinCreated;
  final bool authenticated;
  final bool pinChanged;
  const AuthState({this.loading = false, this.error, this.otpSent = false, this.pinCreated = false, this.authenticated = false, this.pinChanged = false});
  AuthState copyWith({bool? loading, String? error, bool clearError = false, bool? otpSent, bool? pinCreated, bool? authenticated, bool? pinChanged}) =>
      AuthState(loading: loading ?? this.loading, error: clearError ? null : (error ?? this.error), otpSent: otpSent ?? this.otpSent, pinCreated: pinCreated ?? this.pinCreated, authenticated: authenticated ?? this.authenticated, pinChanged: pinChanged ?? this.pinChanged);
  @override
  List<Object?> get props => [loading, error, otpSent, pinCreated, authenticated, pinChanged];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  int _otpAttempts = 0;
  AuthBloc() : super(const AuthState()) {
    on<MobileSubmitted>(_onMobile);
    on<OtpVerified>(_onOtp);
    on<PinCreated>(_onCreatePin);
    on<PinEntered>(_onEnterPin);
    on<PinChanged>(_onChangePin);
    on<AuthReset>((e, emit) => emit(const AuthState()));
    on<AuthClearError>((e, emit) => emit(state.copyWith(clearError: true)));
  }

  Future<void> _onMobile(MobileSubmitted e, Emitter<AuthState> emit) async {
    emit(state.copyWith(loading: true, clearError: true));
    await Future.delayed(const Duration(milliseconds: 600));
    if (e.mobile.length != 10) {
      emit(state.copyWith(loading: false, error: 'Enter 10-digit mobile'));
      return;
    }
    // random 50% error simulation for UI cross-check (after validation)
    if (Random().nextBool()) {
      emit(state.copyWith(loading: false, error: 'Mobile number is not registered.\nPlease enter a registered mobile number or contact your admin.'));
      return;
    }
    emit(state.copyWith(loading: false, clearError: true, otpSent: true));
  }

  Future<void> _onOtp(OtpVerified e, Emitter<AuthState> emit) async {
    _otpAttempts++;
    if (e.code == '1234') {
      _otpAttempts = 0;
      emit(state.copyWith(clearError: true, otpSent: true));
      return;
    }
    if (_otpAttempts >= 3) {
      emit(state.copyWith(error: 'Too many attempts, try later'));
      return;
    }
    emit(state.copyWith(error: 'Invalid OTP'));
  }

  Future<void> _onCreatePin(PinCreated e, Emitter<AuthState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pin', e.pin);
    emit(state.copyWith(pinCreated: true));
  }

  Future<void> _onEnterPin(PinEntered e, Emitter<AuthState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('pin') ?? '1234';
    if (e.pin == saved) {
      emit(state.copyWith(clearError: true, authenticated: true));
    } else {
      emit(state.copyWith(error: 'Incorrect PIN'));
    }
  }

  Future<void> _onChangePin(PinChanged e, Emitter<AuthState> emit) async {
    emit(state.copyWith(loading: true, clearError: true));
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('pin') ?? '1234';
    if (e.currentPin != saved) {
      emit(state.copyWith(loading: false, error: 'Incorrect current PIN'));
      return;
    }
    await prefs.setString('pin', e.newPin);
    emit(state.copyWith(loading: false, clearError: true, pinChanged: true));
  }
}
