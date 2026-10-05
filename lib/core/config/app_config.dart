import 'package:flutter/foundation.dart';
import 'app_environment.dart';

class AppConfig {
  AppConfig._();

  static AppEnvironment _env = AppEnvironment.stag;

  static AppEnvironment get environment => _env;

  static void setEnvironment(AppEnvironment env) => _env = env;

  static const String apiSuffix = '/api/v1';

  static String get apiBaseUrl {
    switch (_env) {
      case AppEnvironment.stag:
        // ponytail: real host not handed over yet — swap here per env.
        return 'https://pwn.appristine.in';
      case AppEnvironment.live:
        return 'https://api.thefivespirits.com';
    }
  }

  static String fullUrl(String path) {
    if (path.trim().isEmpty) return '';
    var url = path.trim();
    if (url.contains('localhost:8000') || url.contains('127.0.0.1:8000')) {
      url = url
          .replaceAll('http://localhost:8000', apiBaseUrl)
          .replaceAll('http://127.0.0.1:8000', apiBaseUrl);
    }
    String result;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      result = url;
    } else {
      final base = apiBaseUrl.endsWith('/')
          ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
          : apiBaseUrl;
      final p = url.startsWith('/') ? url : '/$url';
      if (p.startsWith('/uploads/')) {
        result = '$base$p';
      } else {
        result = '$base$apiSuffix$p';
      }
    }
    debugPrint('[AppConfig.fullUrl] path="$path" => fullUrl="$result"');
    return result;
  }
}
