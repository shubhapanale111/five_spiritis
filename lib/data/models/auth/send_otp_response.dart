import '../../../core/base/base_response.dart';
import '../../../core/base/json_source.dart';

/// Response of POST /auth/employee/request-otp.
class SendOtpResponse extends BaseResponse {
  final String deviceId;
  final String mobileNumber;
  final String username;
  final String otp;
  final String otpExpiresAt;

  const SendOtpResponse({
    required super.success,
    required super.status,
    required super.message,
    this.deviceId = '',
    this.mobileNumber = '',
    this.username = '',
    this.otp = '',
    this.otpExpiresAt = '',
    super.timestamp,
    super.path,
  });

  factory SendOtpResponse.fromJson(JsonSource json) {
    final data = json.objectOrEmpty('data');
    return SendOtpResponse(
      success: json.boolean('success'),
      status: json.integer('status'),
      message: json.string('message'),
      timestamp: json.stringOrNull('timestamp'),
      path: json.stringOrNull('path'),
      // ponytail: backend sends both spellings — primary key first, alias as fallback.
      deviceId: data.string('deviceId', data.string('deviceID')),
      mobileNumber: data.string('mobileNumber'),
      username: data.string('username', data.string('userName')),
      otp: data.string('otp'),
      otpExpiresAt: data.string('otpExpiresAt'),
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'status': status,
        'message': message,
        'timestamp': timestamp,
        'path': path,
        'data': {
          'deviceId': deviceId,
          'mobileNumber': mobileNumber,
          'username': username,
          'otp': otp,
          'otpExpiresAt': otpExpiresAt,
        },
      };
}
