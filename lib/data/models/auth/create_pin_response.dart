import '../../../core/base/base_response.dart';
import '../../../core/base/json_source.dart';

/// Response of POST /auth/employee/pin/create (data is null today).
class CreatePinResponse extends BaseResponse {
  const CreatePinResponse({
    required super.success,
    required super.status,
    required super.message,
    super.timestamp,
    super.path,
  });

  factory CreatePinResponse.fromJson(JsonSource json) => CreatePinResponse(
        success: json.boolean('success'),
        status: json.integer('status'),
        message: json.string('message'),
        timestamp: json.stringOrNull('timestamp'),
        path: json.stringOrNull('path'),
      );
}
