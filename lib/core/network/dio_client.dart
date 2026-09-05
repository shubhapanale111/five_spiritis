import 'package:dio/dio.dart';

import '../cache/cache_helper.dart';
import '../cache/pref_keys.dart';
import '../config/app_config.dart';
import 'connectivity_service.dart';

class DioClient {
  late final Dio dio;

  DioClient({String? baseUrl}) {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl ?? '${AppConfig.apiBaseUrl}${AppConfig.apiSuffix}',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));
    dio.interceptors.addAll([
      LogInterceptor(requestBody: true, responseBody: true),
      // ponytail: offline guard + auth header; retry queue when real API matters.
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (!ConnectivityService.instance.isOnline) {
            handler.reject(DioException.connectionError(
              requestOptions: options,
              reason: 'No internet connection',
            ));
            return;
          }
          final token = CacheHelper.getString(PrefKeys.authToken);
          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    ]);
  }
}