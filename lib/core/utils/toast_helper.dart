import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'p_text.dart';
import 'sdp.dart';

/// Single toast helper: error = red + alert icon, normal = dark + dot; auto-dismisses after 2.5s.
class ToastHelper {
  ToastHelper._();

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.error : AppColors.textDark,
        margin: EdgeInsets.symmetric(
          horizontal: 16.sdpSpace,
          vertical: 20.sdpSpace,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: 16.sdpSpace,
          vertical: 12.sdpSpace,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.sdpRadius),
        ),
        duration: const Duration(milliseconds: 2500),
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.circle,
              size: isError ? 20 : 10,
              color: Colors.white,
            ),
            SizedBox(width: 10.sdpSpace),
            Expanded(
              child: PText.title(
                message,
                fontColor: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}