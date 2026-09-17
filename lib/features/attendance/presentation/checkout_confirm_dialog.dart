import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';

class CheckoutConfirmDialog extends StatelessWidget {
  const CheckoutConfirmDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.sdpRadius),
        ),
        child: const CheckoutConfirmDialog(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24.sdpSpace),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64.sdpSize,
            height: 64.sdpSize,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F5E9),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Icons.check_circle_outline_rounded,
                color: const Color(0xFF2E7D32),
                size: 36.sdpIcon,
              ),
            ),
          ),
          SizedBox(height: 16.sdpSpace),
          PText.heading3(
            AppStrings.checkOutQuestion,
            fontWeight: FontWeight.w700,
            fontColor: AppColors.textDark,
            align: TextAlign.center,
          ),
          SizedBox(height: 8.sdpSpace),
          PText.subTitle(
            'All your assigned tasks are completed. Ready to end your shift?',
            fontColor: AppColors.textGrey,
            align: TextAlign.center,
          ),
          SizedBox(height: 20.sdpSpace),
          PrimaryButton(
            label: AppStrings.confirmCheckOut,
            onPressed: () => Navigator.pop(context, true),
          ),
          SizedBox(height: 12.sdpSpace),
          SizedBox(
            width: double.infinity,
            height: 48.sdpSize,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.sdpRadius),
                ),
                side: const BorderSide(color: AppColors.border),
              ),
              child: PText.title(
                AppStrings.cancel,
                fontWeight: FontWeight.w600,
                fontColor: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}