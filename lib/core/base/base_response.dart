abstract class BaseResponse {
  final bool success;
  final int status;
  final String message;
  final String? timestamp;
  final String? path;

  BaseResponse({
    required this.success,
    required this.status,
    required this.message,
    this.timestamp,
    this.path,
  });

  bool get isSuccess => success && status >= 200 && status < 300;

  factory BaseResponse.fromJson(Map<String, dynamic> json) {
    return _BaseResponseImpl.fromJson(json);
  }
}

class _BaseResponseImpl extends BaseResponse {
  _BaseResponseImpl({
    required super.success,
    required super.status,
    required super.message,
    super.timestamp,
    super.path,
  });

  factory _BaseResponseImpl.fromJson(Map<String, dynamic> json) {
    return _BaseResponseImpl(
      success: json['success'] as bool? ?? json['isSuccess'] as bool? ?? false,
      status: (json['status'] as num?)?.toInt() ?? 0,
      message: json['message'] as String? ?? '',
      timestamp: json['timestamp'] as String?,
      path: json['path'] as String?,
    );
  }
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
