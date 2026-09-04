import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../utils/p_text.dart';
import '../utils/sdp.dart';
import 'primary_button.dart';

/// Exit gate dialog (home tab + enter-pin page). Returns true when the user
/// confirms; callers kill the app via `SystemNavigator.pop()`.
Future<bool> showExitAppDialog(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black54,
    builder: (_) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.sdpSpace),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.sdpRadius),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PText.heading3(
              AppStrings.exitApp,
              fontWeight: FontWeight.w700,
            ),
            SizedBox(height: 8.sdpSpace),
            PText.subTitle(
              AppStrings.exitAppMsg,
              fontColor: AppColors.textGrey,
            ),
            SizedBox(height: 20.sdpSpace),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: AppStrings.cancel,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                SizedBox(width: 12.sdpSpace),
                Expanded(
                  child: PrimaryButton(
                    label: AppStrings.exitApp,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return ok ?? false;
}
