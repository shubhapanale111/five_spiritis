import 'package:dio/dio.dart';

import '../../core/base/json_source.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../models/auth_models.dart';
import '../models/notification/fcm_token_request.dart';

AuthRepository resolveAuthRepository() => ApiAuthRepository(DioClient().dio);

abstract class AuthRepository {
  Future<SendOtpResponse> sendOtp({
    required String mobileNumber,
    required String deviceId,
    Map<String, dynamic> deviceInfo,
  });
  Future<VerifyOtpResponse> verifyOtp({
    required String mobileNumber,
    required String code,
    required String deviceId,
    Map<String, dynamic> deviceInfo,
  });
  Future<CreatePinResponse> createPin(String pin);
  Future<VerifyPinResponse> verifyPin(String pin, {Map<String, dynamic> deviceInfo});
  Future<ChangePinResponse> changePin({required String currentPin, required String newPin});
  Future<void> updateFcmToken(String fcmToken);
  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  final Dio dio;

  ApiAuthRepository(this.dio);

  @override
  Future<SendOtpResponse> sendOtp({
    required String mobileNumber,
    required String deviceId,
    Map<String, dynamic> deviceInfo = const {},
  }) async {
    final res = await dio.post(
      ApiEndpoints.sendOtp,
      data: SendOtpRequest(
        mobileNumber: mobileNumber,
        deviceId: deviceId,
        deviceInfo: deviceInfo,
      ).toJson(),
    );
    return SendOtpResponse.fromJson(JsonSource(Map<String, dynamic>.from(res.data as Map)));
  }

  @override
  Future<VerifyOtpResponse> verifyOtp({
    required String mobileNumber,
    required String code,
    required String deviceId,
    Map<String, dynamic> deviceInfo = const {},
  }) async {
    final res = await dio.post(
      ApiEndpoints.verifyOtp,
      data: VerifyOtpRequest(
        mobileNumber: mobileNumber,
        code: code,
        deviceId: deviceId,
        deviceInfo: deviceInfo,
      ).toJson(),
    );
    // Model parses the full envelope (success/status/message/data) itself.
    return VerifyOtpResponse.fromJson(
      JsonSource(Map<String, dynamic>.from(res.data as Map)),
    );
  }

  @override
  Future<VerifyPinResponse> verifyPin(String pin, {Map<String, dynamic> deviceInfo = const {}}) async {
    final res = await dio.post(
      ApiEndpoints.pinVerify,
      data: PinVerifyRequest(pin: pin, deviceInfo: deviceInfo).toJson(),
    );
    return VerifyPinResponse.fromJson(JsonSource(Map<String, dynamic>.from(res.data as Map)));
  }

  @override
  Future<CreatePinResponse> createPin(String pin) async {
    final res = await dio.post(ApiEndpoints.pinCreate, data: PinCreateRequest(pin: pin).toJson());
    return CreatePinResponse.fromJson(JsonSource(Map<String, dynamic>.from(res.data as Map)));
  }

  @override
  Future<ChangePinResponse> changePin({required String currentPin, required String newPin}) async {
    final res = await dio.post(
      ApiEndpoints.pinChange,
      data: PinChangeRequest(currentPin: currentPin, newPin: newPin).toJson(),
    );
    return ChangePinResponse.fromJson(JsonSource(Map<String, dynamic>.from(res.data as Map)));
  }

  @override
  Future<void> updateFcmToken(String fcmToken) async {
    await dio.post(
      ApiEndpoints.fcmToken,
      data: FcmTokenRequest(fcmToken).toJson(),
    );
  }

  @override
  Future<void> logout() async {
    await dio.post(ApiEndpoints.logout);
  }
}
