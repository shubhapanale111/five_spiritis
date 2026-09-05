import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Converts any thrown error to a user-friendly message. Backend error
/// messages (response body `message`/`error`) win over status-code defaults.
String mapError(Object error, {String fallback = 'Something went wrong. Try again.'}) {
  if (error is ApiException) return error.message;
  if (error is DioException) return _mapDio(error, fallback);
  final msg = error.toString();
  if (msg.startsWith('Exception: ')) return msg.substring('Exception: '.length);
  return msg;
}

String _mapDio(DioException e, String fallback) {
  final data = e.response?.data;
  if (data is Map) {
    final bodyMsg = data['message'] ?? data['error'];
    if (bodyMsg is String && bodyMsg.trim().isNotEmpty) return bodyMsg.trim();
  }
  switch (e.type) {
    case DioExceptionType.connectionError:
      return 'No internet connection. Please check and try again.';
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return 'Request timed out. Please try again.';
    case DioExceptionType.badResponse:
      break;
    default:
      return fallback;
  }
  switch (e.response?.statusCode) {
    case 401:
      return 'Session expired. Please login again.';
    case 403:
      return 'You do not have permission to do this.';
    case 404:
      return 'Requested resource not found.';
    case 429:
      return 'Too many requests. Please try again later.';
    case 500:
    case 502:
    case 503:
    case 504:
      return 'Server is busy. Please try again later.';
    default:
      return fallback;
  }
}