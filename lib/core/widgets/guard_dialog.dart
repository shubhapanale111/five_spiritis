import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'app_dialog.dart';


class GuardDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final VoidCallback? onConfirm;

  const GuardDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = 'OK',
    this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'OK',
    VoidCallback? onConfirm,
  }) {
    return AppDialog.show(
      context,
      title: title,
      message: message,
      icon: 'alert',
      iconColor: AppColors.error,
      confirmText: confirmText,
      onConfirm: onConfirm,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: title,
      message: message,
      icon: 'alert',
      iconColor: AppColors.error,
      confirmText: confirmText,
      onConfirm: onConfirm,
    );
  }
}