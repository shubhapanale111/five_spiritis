import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/app_font.dart';
import '../utils/sdp.dart';
import 'app_cards.dart';
import 'primary_button.dart';

/// Figma modal: 320 wide, radius 16, IconCircle + Title + Message + PrimaryButton.
Future<void> showAppDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String icon,
  Color? iconColor,
  Color? iconBg,
  String confirmText = 'Continue',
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
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppFont.of(AppFontLevel.heading4, weight: FontWeight.w700, color: AppColors.textDark),
            ),
            SizedBox(height: 8.sdpSpace),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppFont.of(AppFontLevel.subTitle, color: AppColors.textGrey),
            ),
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
  String confirmText = 'Continue',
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
