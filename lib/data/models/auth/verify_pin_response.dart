import '../../../core/base/base_response.dart';
import '../../../core/base/json_source.dart';
import '../login_response.dart';

/// Response of POST /auth/employee/pin/verify — a login-style call that
/// returns the authenticated employee under `data.user`.
class VerifyPinResponse extends BaseResponse {
  final UserData user;

  const VerifyPinResponse({
    required super.success,
    required super.status,
    required super.message,
    this.user = const UserData(),
    super.timestamp,
    super.path,
  });

  factory VerifyPinResponse.fromJson(JsonSource json) {
    final data = json.objectOrEmpty('data');
    return VerifyPinResponse(
      success: json.boolean('success'),
      status: json.integer('status'),
      message: json.string('message'),
      timestamp: json.stringOrNull('timestamp'),
      path: json.stringOrNull('path'),
      user: UserData.fromJson(data.objectOrEmpty('user')),
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'status': status,
        'message': message,
        'timestamp': timestamp,
        'path': path,
        'data': {'user': user.toJson()},
      };
}
