import '../constants/app_strings.dart';

/// The only supported font families. Family names live in AppStrings
/// (single source); this enum is the typed API over them.
enum AppFontFamily {
  outfit,
  unbounded;

  String get value => switch (this) {
        AppFontFamily.outfit => AppStrings.fontOutfit,
        AppFontFamily.unbounded => AppStrings.fontUnbounded,
      };
}
