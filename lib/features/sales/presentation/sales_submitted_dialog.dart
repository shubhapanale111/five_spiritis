import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';
import '../../dashboard/presentation/dashboard_screen.dart';

class SalesSubmittedDialog extends StatelessWidget {
  const SalesSubmittedDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.sdpRadius),
        ),
        child: const SalesSubmittedDialog(),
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
            child: const Center(
              child: Icon(Icons.check, color: Colors.white, size: 28),
            ),
          ),
          SizedBox(height: 16.sdpSpace),
          const PText.heading3(
            AppStrings.salesSubmitted,
            fontWeight: FontWeight.w700,
            align: TextAlign.center,
          ),
          SizedBox(height: 8.sdpSpace),
          const PText.medium(
            AppStrings.salesSubmittedMsg,
            fontColor: AppColors.textGrey,
            align: TextAlign.center,
          ),
          SizedBox(height: 24.sdpSpace),
          PrimaryButton(
            label: AppStrings.done,
            onPressed: () {
              DashboardScreen.tabNotifier.value = 1;
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil(AppRoutes.dashboard, (route) => false);
            },
          ),
        ],
      ),
    );
  }
}
