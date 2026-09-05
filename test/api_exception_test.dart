import 'package:dio/dio.dart';
import 'package:five_spirits/core/network/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mapError passes ApiException message through', () {
    expect(mapError(const ApiException('Invalid OTP')), 'Invalid OTP');
  });

  test('mapError strips Exception wrapper', () {
    expect(mapError(Exception('Incorrect PIN')), 'Incorrect PIN');
  });

  test('mapError maps Dio connection errors to friendly text', () {
    final e = DioException(
      requestOptions: RequestOptions(path: '/x'),
      type: DioExceptionType.connectionError,
    );
    expect(mapError(e), contains('No internet connection'));
  });

  test('mapError prefers backend message over status default', () {
    final e = DioException(
      requestOptions: RequestOptions(path: '/x'),
      response: Response(
        requestOptions: RequestOptions(path: '/x'),
        statusCode: 401,
        data: {'message': 'Invalid OTP'},
      ),
      type: DioExceptionType.badResponse,
    );
    expect(mapError(e), 'Invalid OTP');
  });
}