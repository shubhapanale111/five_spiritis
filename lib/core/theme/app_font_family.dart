import '../constants/app_strings.dart';

/// Supported font families; names live in AppStrings (single source).
enum AppFontFamily {
  outfit,
  unbounded;

  String get value => switch (this) {
        AppFontFamily.outfit => AppStrings.fontOutfit,
        AppFontFamily.unbounded => AppStrings.fontUnbounded,
      };
}
