import 'json_source.dart';

class BaseResponse {
  final bool success;
  final int status;
  final String message;
  final String? timestamp;
  final String? path;

  const BaseResponse({
    required this.success,
    required this.status,
    required this.message,
    this.timestamp,
    this.path,
  });

  bool get isSuccess => success && status >= 200 && status < 300;

  factory BaseResponse.fromJson(JsonSource json) => BaseResponse(
        success: json.boolean('success') || json.boolean('isSuccess'),
        status: json.integer('status'),
        message: json.string('message'),
        timestamp: json.stringOrNull('timestamp'),
        path: json.stringOrNull('path'),
      );
}

class ApiResponse<T> {
  final int status;
  final T data;
  final String message;
  final bool success;

  ApiResponse({
    required this.status,
    required this.data,
    required this.message,
    required this.success,
  });

  bool get isSuccess => success && status >= 200 && status < 300;

  factory ApiResponse.fromResponse({
    required int statusCode,
    required dynamic rawData,
    required T Function(dynamic) extractor,
    String message = '',
  }) {
    final extracted = extractor(rawData);
    return ApiResponse<T>(
      status: statusCode,
      data: extracted,
      message: message,
      success: statusCode >= 200 && statusCode < 300,
    );
  }
}