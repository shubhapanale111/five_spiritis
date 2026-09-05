import 'package:flutter/material.dart';

import '../utils/sdp.dart';
import 'app_font_family.dart';

/// Semantic font-level ladder; size and family are decoupled (any level can override family).
enum AppFontLevel {
  heading1,
  heading2,
  heading3,
  heading4,
  appName,
  title,
  bigText,
  subTitle,
  medium,
  small,
  label,
  extraSmall,
  caption,
  verySmall,
}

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

  
  static AppFontFamily defaultFamilyOf(AppFontLevel level) => switch (level) {
        AppFontLevel.heading1 ||
        AppFontLevel.heading2 ||
        AppFontLevel.heading3 ||
        AppFontLevel.appName =>
          AppFontFamily.unbounded,
        _ => AppFontFamily.outfit,
      };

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
