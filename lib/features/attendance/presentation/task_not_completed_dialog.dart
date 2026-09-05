import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';

class TaskNotCompletedDialog extends StatefulWidget {
  const TaskNotCompletedDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.sdpRadius),
        ),
        child: const TaskNotCompletedDialog(),
      ),
    );
  }

  @override
  State<TaskNotCompletedDialog> createState() => _TaskNotCompletedDialogState();
}

class _TaskNotCompletedDialogState extends State<TaskNotCompletedDialog> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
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
              color: Color(0xFFFFEBEE),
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
            AppStrings.taskNotCompleted,
            fontWeight: FontWeight.w700,
            fontColor: AppColors.textDark,
          ),
          SizedBox(height: 8.sdpSpace),
          PText.subTitle(
            AppStrings.pendingTasksReasonMsg,
            fontColor: AppColors.textGrey,
            align: TextAlign.center,
          ),
          SizedBox(height: 16.sdpSpace),
          TextField(
            controller: _ctrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: AppStrings.enterReasonHint,
              hintStyle: AppFont.of(
                AppFontLevel.subTitle,
                color: const Color(0xFFBBBBBB),
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.sdpRadius),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.sdpRadius),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.sdpRadius),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
          SizedBox(height: 16.sdpSpace),
          PrimaryButton(
            label: AppStrings.submitAndCheckOut,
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
                AppStrings.back,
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