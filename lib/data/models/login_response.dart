import '../../core/base/base_response.dart';

class UserData {
  final String id;
  final String name;
  final String mobile;
  final String deviceId;
  UserData({required this.id, required this.name, required this.mobile, required this.deviceId});
  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        mobile: json['mobile'] as String? ?? '',
        deviceId: json['deviceId'] as String? ?? '',
      );
}

class LoginResponse extends BaseResponse {
  final UserData? data;
  LoginResponse({
    required super.success,
    required super.status,
    required super.message,
    this.data,
    super.timestamp,
    super.path,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final base = BaseResponse.fromJson(json);
    return LoginResponse(
      success: base.success,
      status: base.status,
      message: base.message,
      timestamp: base.timestamp,
      path: base.path,
      data: json['data'] != null ? UserData.fromJson(json['data'] as Map<String, dynamic>) : null,
    );
  }
}
