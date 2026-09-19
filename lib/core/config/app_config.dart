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
    if (path.trim().isEmpty) return '';
    final url = path.trim();
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    final base = apiBaseUrl.endsWith('/')
        ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
        : apiBaseUrl;
    final p = url.startsWith('/') ? url : '/$url';
    if (p.startsWith('/uploads/')) {
      return '$base$p';
    }
    return '$base$apiSuffix$p';
  }
}
