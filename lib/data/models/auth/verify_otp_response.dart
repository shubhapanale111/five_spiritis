import '../../../core/base/base_response.dart';
import '../../../core/base/json_source.dart';
import '../login_response.dart';

class VerifyOtpResponse extends BaseResponse {
  final String accessToken;
  final UserData user;

  const VerifyOtpResponse({
    required super.success,
    required super.status,
    required super.message,
    this.accessToken = '',
    this.user = const UserData(),
    super.timestamp,
    super.path,
  });

  factory VerifyOtpResponse.fromJson(JsonSource json) {
    final data = json.objectOrEmpty('data');
    return VerifyOtpResponse(
      success: json.boolean('success'),
      status: json.integer('status'),
      message: json.string('message'),
      timestamp: json.stringOrNull('timestamp'),
      path: json.stringOrNull('path'),
      accessToken: data.string('accessToken'),
      user: UserData.fromJson(data.objectOrEmpty('user')),
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'status': status,
        'message': message,
        'timestamp': timestamp,
        'path': path,
        'data': {'accessToken': accessToken, 'user': user.toJson()},
      };
}
