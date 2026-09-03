import 'package:dio/dio.dart';

import 'connectivity_service.dart';

class DioClient {
  late final Dio dio;

  DioClient({String baseUrl = 'https://api.fivespirits.local'}) {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));
    dio.interceptors.addAll([
      LogInterceptor(requestBody: true, responseBody: true),
      // ponytail: offline guard, no queue — add retry queue when real API lands (5 Sept).
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (!ConnectivityService.instance.isOnline) {
            handler.reject(DioException.connectionError(
              requestOptions: options,
              reason: 'No internet connection',
            ));
          } else {
            handler.next(options);
          }
        },
      ),
    ]);
  }
}
