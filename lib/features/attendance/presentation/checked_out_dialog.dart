import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/attendance_store.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';

class CheckedOutDialog extends StatelessWidget {
  final String time;

  const CheckedOutDialog({super.key, required this.time});

  static Future<void> show(
    BuildContext context, {
    required String time,
  }) async {
    AttendanceStore.setCheckedOut(time);
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.sdpRadius),
        ),
        child: CheckedOutDialog(time: time),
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
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SvgPicture.asset(
                AppAssets.checkCircle,
                width: 28.sdpIcon,
                height: 28.sdpIcon,
              ),
            ),
          ),
          SizedBox(height: 16.sdpSpace),
          PText.heading3(
            AppStrings.checkedOutSuccessfully,
            fontWeight: FontWeight.w700,
            fontColor: AppColors.textDark,
            align: TextAlign.center,
          ),
          SizedBox(height: 8.sdpSpace),
          PText.subTitle(
            AppStrings.attendanceRecordedSimpleMsg,
            fontColor: AppColors.textGrey,
            align: TextAlign.center,
          ),
          SizedBox(height: 24.sdpSpace),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 16.sdpSpace),
            decoration: BoxDecoration(
              color: AppColors.tanLight,
              borderRadius: BorderRadius.circular(12.sdpRadius),
            ),
            child: Column(
              children: [
                PText.small(
                  AppStrings.checkOutUpper,
                  fontWeight: FontWeight.w600,
                  fontColor: AppColors.primary,
                ),
                SizedBox(height: 4.sdpSpace),
                PText.heading2(
                  time,
                  fontWeight: FontWeight.w700,
                  fontColor: AppColors.textDark,
                ),
              ],
            ),
          ),
          SizedBox(height: 24.sdpSpace),
          PrimaryButton(
            label: AppStrings.done,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}