import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';

/// Success modal after submitting task completion proof — matches Figma
/// "completion-submitted-successfully": tan check circle + title + message + Done.

Future<void> showCompletionSubmittedDialog(BuildContext context) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.sdpRadius),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.sdpSize,
              height: 64.sdpSize,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(Icons.check, color: Colors.white, size: 28),
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            PText.heading3(
              AppStrings.completionSubmitted,
              fontWeight: FontWeight.w700,
              fontColor: AppColors.textDark,
              align: TextAlign.center,
            ),
            PText.heading3(
              AppStrings.successfully,
              fontWeight: FontWeight.w700,
              fontColor: AppColors.textDark,
              align: TextAlign.center,
            ),
            SizedBox(height: 8.sdpSpace),
            PText.subTitle(
              AppStrings.completionSubmittedMsg,
              fontColor: AppColors.textGrey,
              align: TextAlign.center,
            ),
            SizedBox(height: 24.sdpSpace),
            PrimaryButton(
              label: AppStrings.done,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    ),
  );
}
