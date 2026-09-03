import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../utils/sdp.dart';
import 'app_cards.dart';
import 'primary_button.dart';
import '../utils/p_text.dart';
import '../constants/app_strings.dart';

/// Figma modal: 320 wide, radius 16, IconCircle + Title + Message + PrimaryButton.
Future<void> showAppDialog({
  required BuildContext context,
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.sdpRadius)),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconCircle(icon: icon, color: iconColor, bg: iconBg),
            SizedBox(height: 16.sdpSpace),
            PText.heading4(title, fontWeight: FontWeight.w700, fontColor: AppColors.textDark, align: TextAlign.center),
            SizedBox(height: 8.sdpSpace),
            PText.subTitle(message, fontColor: AppColors.textGrey, align: TextAlign.center),
            SizedBox(height: 24.sdpSpace),
            PrimaryButton(label: confirmText, onPressed: () {
              Navigator.pop(context);
              onConfirm?.call();
            }),
          ],
        ),
      ),
    ),
  );
}

/// Success dialog — check-circle tan.
Future<void> showSuccessDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmText = AppStrings.continueText,
  VoidCallback? onConfirm,
}) {
  return showAppDialog(
    context: context,
    title: title,
    message: message,
    icon: 'check-circle',
    confirmText: confirmText,
    onConfirm: onConfirm,
  );
}

/// Guard/Warning dialog — alert red.
Future<void> showGuardDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmText = 'OK',
  VoidCallback? onConfirm,
}) {
  return showAppDialog(
    context: context,
    title: title,
    message: message,
    icon: 'alert',
    iconColor: AppColors.error,
    confirmText: confirmText,
    onConfirm: onConfirm,
  );
}