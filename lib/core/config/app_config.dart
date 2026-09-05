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
        return 'https://api.fivespirits.local';
    }
  }

  static String fullUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final base = apiBaseUrl.endsWith('/')
        ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
        : apiBaseUrl;
    final p = path.startsWith('/') ? path : '/$path';
    return '$base$apiSuffix$p';
  }
}
