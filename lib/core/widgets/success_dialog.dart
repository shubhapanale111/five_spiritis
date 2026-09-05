import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import 'app_dialog.dart';


class SuccessDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final VoidCallback? onConfirm;

  const SuccessDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = AppStrings.continueText,
    this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = AppStrings.continueText,
    VoidCallback? onConfirm,
  }) {
    return AppDialog.show(
      context,
      title: title,
      message: message,
      icon: 'check-circle',
      confirmText: confirmText,
      onConfirm: onConfirm,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: title,
      message: message,
      icon: 'check-circle',
      confirmText: confirmText,
      onConfirm: onConfirm,
    );
  }
}