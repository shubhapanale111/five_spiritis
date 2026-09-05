import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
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
              color: AppColors.tanLight,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SvgPicture.asset(
                AppAssets.alert,
                width: 28.sdpIcon,
                height: 28.sdpIcon,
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
          PText.title(
            AppStrings.todaysTasks,
            fontWeight: FontWeight.w600,
            fontColor: AppColors.textDark,
          ),
          SizedBox(height: 12.sdpSpace),
          Row(
            children: [
              Expanded(
                child: _TaskStat(
                  '2',
                  'Pending',
                  const Color(0xFFFFEBEE),
                  const Color(0xFFC62828),
                ),
              ),
              SizedBox(width: 12.sdpSpace),
              Expanded(
                child: _TaskStat(
                  '1',
                  'Due Today',
                  const Color(0xFFE8F5E9),
                  const Color(0xFF2E7D32),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.sdpSpace),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.sdpSpace),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(8.sdpRadius),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  AppAssets.alert,
                  width: 16.sdpIcon,
                  height: 16.sdpIcon,
                ),
                SizedBox(width: 8.sdpSpace),
                Expanded(
                  child: PText.small(
                    AppStrings.highPriorityPendingMsg,
                    fontColor: const Color(0xFFC62828),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.sdpSpace),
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

class _TaskStat extends StatelessWidget {
  final String num;
  final String label;
  final Color bg;
  final Color fg;

  const _TaskStat(this.num, this.label, this.bg, this.fg);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.sdpSpace),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.sdpRadius),
      ),
      child: Column(
        children: [
          PText.heading2(num, fontWeight: FontWeight.w800, fontColor: fg),
          SizedBox(height: 4.sdpSpace),
          PText.small(label, fontColor: fg),
        ],
      ),
    );
  }
}