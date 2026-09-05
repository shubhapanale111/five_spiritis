import '../../../core/base/base_response.dart';
import '../../../core/base/json_source.dart';

/// Response of POST /auth/employee/pin/change (data is null today).
class ChangePinResponse extends BaseResponse {
  const ChangePinResponse({
    required super.success,
    required super.status,
    required super.message,
    super.timestamp,
    super.path,
  });

  factory ChangePinResponse.fromJson(JsonSource json) => ChangePinResponse(
        success: json.boolean('success'),
        status: json.integer('status'),
        message: json.string('message'),
        timestamp: json.stringOrNull('timestamp'),
        path: json.stringOrNull('path'),
      );
}
