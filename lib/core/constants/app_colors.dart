import 'package:flutter/material.dart';

class AppColors {
  // Figma brand palette — file_key VbCgXvlnyXPoytV2zPHg56 (docs/figma/file_VbCgXvlnyXPoytV2zPHg56.json)
  static const primary = Color(0xFFC99D7B);
  static const primaryLight = Color(0xFFC9A07E);

  //static const scaffold = Color(0xFFFAF9F6);
  static const scaffold = Color(0xFFFBF7F2);
  static const card = Color(0xFFFFFFFF);
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const transparent = Color(0x00000000);
  static const textDark = Color(0xFF111111);
  static const textGrey = Color(0xFF666666);
  static const caption = Color(0xFF7E7E86);
  static const border = Color(0xFFE8E8E8);
  static const borderLight = Color(0xFFF1F3F4);
  static const borderFocused = Color(0xFFC99D7B);
  static const error = Color(0xFFFF3B30);
  static const success = Color(0xFF2E7D32);
  static const tan = Color(0xFFC9A07E);
  static const tanLight = Color(0xFFFBF7F2);
  static const notification = Color(0xFFFFFDF9);
  static const overlay = Color(0x66000000);
  static const shadow = Color(0x14000000);
  static const statCell = Color(
    0xFFEDE5DA,
  ); // stats grid cells — darker than scaffold #FBF7F2
  static const stepperBg = Color(0xFFF5F5F5); // quantity stepper background
  static const qtyBadgeBg = Color(0xFFF0EFEA); // sale card x2 pill bg — PNG light warm grey

  // Finance module status tints — Figma 08-finance
  static const leaf = Color(0xFF739C29); // approved/closed green
  static const amber = Color(0xFFFF8A00); // cancelled orange

  // Tasks module tints — Figma 05-tasks
  static const textSoft = Color(0xFF8A8A8A); // secondary labels #8A8A8A
  static const textBody = Color(0xFF333333); // description body #333333
  static const textDisabled = Color(
    0xFFAAAAAA,
  ); // greyed-out future steps #AAAAAA
  static const greyDot = Color(0xFFD9D9D9); // upcoming milestone circle #D9D9D9
  static const dangerChip = Color(0xFFFFECEC); // High priority chip bg #FFECEC
  static const dangerLight = Color(0xFFFFF0F0); // notice card bg #FFF0F0
  static const dangerBorder = Color(0xFFFFD5D5); // notice card border #FFD5D5
  static const dangerDark = Color(0xFFCC0000); // notice message #CC0000
}
