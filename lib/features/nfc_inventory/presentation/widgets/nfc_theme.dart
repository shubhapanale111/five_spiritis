import 'package:flutter/material.dart';

/// Style tokens specific to the NFC Inventory feature, matching the design.
abstract final class NfcTheme {
  // Brand colors
  static const primary = Color(0xFF915C38);
  static const primaryDark = Color(0xFF7A4A28);
  static const primaryLight = Color(0xFFF3EAE1);
  static const primaryBorder = Color(0xFFE4D5C7);

  // Backgrounds
  static const scaffold = Color(0xFFFBF7F2);
  static const card = Colors.white;
  static const beigeBox = Color(0xFFF7EFE7);
  static const stepperBg = Color(0xFFF5EFE8);
  static const inputBg = Colors.white;

  // Borders
  static const border = Color(0xFFEAE2D8);
  static const borderLight = Color(0xFFF2ECE4);

  // Text
  static const textDark = Color(0xFF1E1A17);
  static const textMuted = Color(0xFF7E736B);
  static const textCaption = Color(0xFF8C8075);

  // Status
  static const danger = Color(0xFFD64D43);
  static const dangerLight = Color(0xFFFDF0ED);
  static const dangerBorder = Color(0xFFF7D8D3);

  static const success = Color(0xFF2E7D32);
  static const successLight = Color(0xFFE8F5E9);
  static const successBorder = Color(0xFFC8E6C9);

  // Card Decoration
  static BoxDecoration cardDecoration({
    Color? color,
    Color? borderColor,
    double radius = 16,
  }) =>
      BoxDecoration(
        color: color ?? card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? border, width: 1),
      );
}

