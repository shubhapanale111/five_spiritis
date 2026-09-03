import 'package:flutter/material.dart';

import '../utils/sdp.dart';
import 'app_font_family.dart';

/// Font size ladder: 30 → 8, semantic names. Default family per level;
/// any level can override to either family (size and family are decoupled).
enum AppFontLevel {
  heading1, // 30  — Unbounded default (hero / wordmark)
  heading2, // 24  — Unbounded default
  heading3, // 20  — Unbounded default
  heading4, // 18  — Outfit default
  appName, // 22  — Unbounded (Five Spirits wordmark)
  title, // 16  — Outfit
  bigText, // 16  — Outfit (alias size of title)
  subTitle, // 14  — Outfit
  medium, // 14  — Outfit (alias size of subTitle)
  small, // 12  — Outfit
  label, // 11  — Outfit
  extraSmall, // 10  — Outfit
  caption, // 9   — Outfit
  verySmall, // 8   — Outfit
}

/// Single source of truth for font styling. All text routes through here
/// (via PText or AppFont.of), so only these families/sizes are ever used.
class AppFont {
  AppFont._();

  static double _size(AppFontLevel level) => switch (level) {
        AppFontLevel.heading1 => 30.0.sdpFont,
        AppFontLevel.heading2 => 24.0.sdpFont,
        AppFontLevel.heading3 => 20.0.sdpFont,
        AppFontLevel.heading4 => 18.0.sdpFont,
        AppFontLevel.appName => 22.0.sdpFont,
        AppFontLevel.title || AppFontLevel.bigText => 16.0.sdpFont,
        AppFontLevel.subTitle || AppFontLevel.medium => 14.0.sdpFont,
        AppFontLevel.small => 12.0.sdpFont,
        AppFontLevel.label => 11.0.sdpFont,
        AppFontLevel.extraSmall => 10.0.sdpFont,
        AppFontLevel.caption => 9.0.sdpFont,
        AppFontLevel.verySmall => 8.0.sdpFont,
      };

  /// Default family for a level — hero headings + wordmark use Unbounded, rest Outfit.
  static AppFontFamily defaultFamilyOf(AppFontLevel level) => switch (level) {
        AppFontLevel.heading1 ||
        AppFontLevel.heading2 ||
        AppFontLevel.heading3 ||
        AppFontLevel.appName =>
          AppFontFamily.unbounded,
        _ => AppFontFamily.outfit,
      };

  /// Resolve a TextStyle for a level. Family defaults per level but can be
  /// overridden; color/weight are twirks.
  static TextStyle of(
    AppFontLevel level, {
    AppFontFamily? family,
    Color? color,
    FontWeight? weight,
  }) {
    return TextStyle(
      fontFamily: (family ?? defaultFamilyOf(level)).value,
      fontSize: _size(level),
      fontWeight: weight ?? FontWeight.w400,
      color: color,
    );
  }

  // Semantic level styles (convenience, default family + weight).
  static TextStyle get heading1 => of(AppFontLevel.heading1);
  static TextStyle get heading2 => of(AppFontLevel.heading2);
  static TextStyle get heading3 => of(AppFontLevel.heading3);
  static TextStyle get heading4 => of(AppFontLevel.heading4);
  static TextStyle get appName => of(AppFontLevel.appName, weight: FontWeight.w700);
  static TextStyle get title => of(AppFontLevel.title);
  static TextStyle get bigText => of(AppFontLevel.bigText);
  static TextStyle get subTitle => of(AppFontLevel.subTitle);
  static TextStyle get medium => of(AppFontLevel.medium);
  static TextStyle get small => of(AppFontLevel.small);
  static TextStyle get label => of(AppFontLevel.label);
  static TextStyle get extraSmall => of(AppFontLevel.extraSmall);
  static TextStyle get caption => of(AppFontLevel.caption);
  static TextStyle get verySmall => of(AppFontLevel.verySmall);
}
