import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../utils/p_text.dart';
import '../utils/sdp.dart';
import 'app_cards.dart';
import 'primary_button.dart';

class AppDialog extends StatelessWidget {
  final String title;
  final String message;
  final String icon;
  final Color? iconColor;
  final Color? iconBg;
  final String confirmText;
  final VoidCallback? onConfirm;

  const AppDialog({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    this.iconColor,
    this.iconBg,
    this.confirmText = AppStrings.continueText,
    this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    required String icon,
    Color? iconColor,
    Color? iconBg,
    String confirmText = AppStrings.continueText,
    VoidCallback? onConfirm,
    bool barrierDismissible = false,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.sdpRadius),
        ),
        child: Padding(
          padding: EdgeInsets.all(24.sdpSpace),
          child: AppDialog(
            title: title,
            message: message,
            icon: icon,
            iconColor: iconColor,
            iconBg: iconBg,
            confirmText: confirmText,
            onConfirm: onConfirm,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconCircle(icon: icon, color: iconColor, bg: iconBg),
        SizedBox(height: 16.sdpSpace),
        PText.heading4(
          title,
          fontWeight: FontWeight.w700,
          fontColor: AppColors.textDark,
          align: TextAlign.center,
        ),
        SizedBox(height: 8.sdpSpace),
        PText.subTitle(
          message,
          fontColor: AppColors.textGrey,
          align: TextAlign.center,
        ),
        SizedBox(height: 24.sdpSpace),
        PrimaryButton(
          label: confirmText,
          onPressed: () {
            Navigator.pop(context);
            onConfirm?.call();
          },
        ),
      ],
    );
  }
}