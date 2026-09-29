import 'package:dio/dio.dart';

import '../../app.dart';
import '../../features/sales/models/mock_catalog.dart';
import '../cache/cache_helper.dart';
import '../cache/pref_keys.dart';
import '../config/app_config.dart';
import '../constants/app_routes.dart';
import 'api_endpoints.dart';
import '../utils/attendance_store.dart';
import '../utils/toast_helper.dart';
import 'connectivity_service.dart';

class DioClient {
  late final Dio dio;
  static bool _handling401 = false;

  static Future<void> _handleSessionExpired() async {
    if (_handling401) return;
    _handling401 = true;
    try {
      await CacheHelper.clear();
      AttendanceStore.clear();
      MockCatalog.instance.extraTodaySales.clear();

      final context = FiveSpiritsApp.navigatorKey.currentContext;
      if (context != null && context.mounted) {
        ToastHelper.show(
          context,
          'Session expired. Please log in again.',
          isError: true,
        );
      }

      FiveSpiritsApp.navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.welcome,
        (_) => false,
      );
    } finally {
      _handling401 = false;
    }
  }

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
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            final path = error.requestOptions.path;
            final isAuthFlow = path.contains('/auth/employee/');
            final isBestEffortFcmRegistration =
                path == ApiEndpoints.fcmToken;
            if (!isAuthFlow && !isBestEffortFcmRegistration) {
              await _handleSessionExpired();
            }
          }
          handler.next(error);
        },
      ),
    ]);
  }
}