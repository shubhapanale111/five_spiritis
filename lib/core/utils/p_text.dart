import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/app_font.dart';
import '../theme/app_font_family.dart';

/// The smallest text unit. Always styles through [AppFontLevel] so only the
/// supported families/sizes are used. Prefer the named constructors
/// (PText.label, PText.caption, ...) or pass [level] + optional [family].
class PText extends StatelessWidget {
  final String title;
  final AppFontLevel level;
  final AppFontFamily? family;
  final FontWeight fontWeight;
  final Color fontColor;
  final TextAlign? align;
  final int? maxLines;
  final TextOverflow? overflow;
  final double? height;
  final TextDecoration? decoration;

  const PText(
    this.title, {
    super.key,
    required this.level,
    this.family,
    this.fontWeight = FontWeight.w400,
    this.fontColor = AppColors.textDark,
    this.align,
    this.maxLines,
    this.overflow,
    this.height,
    this.decoration,
  });

  // Named level constructors — default family comes from the level.
  const PText.heading1(this.title, {super.key, this.family, this.fontWeight = FontWeight.w700, this.fontColor = AppColors.textDark, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.heading1;
  const PText.heading2(this.title, {super.key, this.family, this.fontWeight = FontWeight.w700, this.fontColor = AppColors.textDark, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.heading2;
  const PText.heading3(this.title, {super.key, this.family, this.fontWeight = FontWeight.w700, this.fontColor = AppColors.textDark, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.heading3;
  const PText.heading4(this.title, {super.key, this.family, this.fontWeight = FontWeight.w600, this.fontColor = AppColors.textDark, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.heading4;
  const PText.appName(this.title, {super.key, this.family, this.fontWeight = FontWeight.w700, this.fontColor = AppColors.primary, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.appName;
  const PText.title(this.title, {super.key, this.family, this.fontWeight = FontWeight.w600, this.fontColor = AppColors.textDark, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.title;
  const PText.bigText(this.title, {super.key, this.family, this.fontWeight = FontWeight.w500, this.fontColor = AppColors.textDark, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.bigText;
  const PText.subTitle(this.title, {super.key, this.family, this.fontWeight = FontWeight.w500, this.fontColor = AppColors.textDark, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.subTitle;
  const PText.medium(this.title, {super.key, this.family, this.fontWeight = FontWeight.w500, this.fontColor = AppColors.textDark, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.medium;
  const PText.small(this.title, {super.key, this.family, this.fontWeight = FontWeight.w400, this.fontColor = AppColors.textDark, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.small;
  const PText.label(this.title, {super.key, this.family, this.fontWeight = FontWeight.w500, this.fontColor = AppColors.textGrey, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.label;
  const PText.extraSmall(this.title, {super.key, this.family, this.fontWeight = FontWeight.w400, this.fontColor = AppColors.textDark, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.extraSmall;
  const PText.caption(this.title, {super.key, this.family, this.fontWeight = FontWeight.w400, this.fontColor = AppColors.caption, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.caption;
  const PText.verySmall(this.title, {super.key, this.family, this.fontWeight = FontWeight.w400, this.fontColor = AppColors.caption, this.align, this.maxLines, this.overflow, this.height, this.decoration}) : level = AppFontLevel.verySmall;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      maxLines: maxLines ?? 10000,
      overflow: overflow ?? TextOverflow.ellipsis,
      textAlign: align ?? TextAlign.start,
      style: AppFont.of(
        level,
        family: family,
        color: fontColor,
        weight: fontWeight,
      ).copyWith(height: height ?? 1.2, decoration: decoration),
    );
  }
}
