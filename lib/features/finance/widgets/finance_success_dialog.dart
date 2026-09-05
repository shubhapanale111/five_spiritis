import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';

class FinanceSuccessDialog extends StatelessWidget {
  final String title;
  final String buttonText;
  final VoidCallback onAction;

  const FinanceSuccessDialog({
    super.key,
    required this.title,
    required this.buttonText,
    required this.onAction,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String buttonText,
    required VoidCallback onAction,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(ctx).size.width * 0.05,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.sdpRadius),
        ),
        child: SizedBox(
          width: MediaQuery.of(ctx).size.width * 0.9,
          child: FinanceSuccessDialog(
            title: title,
            buttonText: buttonText,
            onAction: onAction,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(32.sdpSpace),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            AppAssets.statusApproved,
            width: 64.sdpSize,
            height: 64.sdpSize,
          ),
          SizedBox(height: 24.sdpSpace),
          PText.heading3(
            title,
            fontWeight: FontWeight.w700,
            align: TextAlign.center,
          ),
          SizedBox(height: 24.sdpSpace),
          PrimaryButton(
            label: buttonText,
            onPressed: () {
              Navigator.pop(context);
              onAction();
            },
          ),
        ],
      ),
    );
  }
}