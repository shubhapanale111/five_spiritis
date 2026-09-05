import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';
import 'finance_widgets.dart';

class FinanceConfirmDialog extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<({String label, String value})> rows;
  final String infoText;

  const FinanceConfirmDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.rows,
    required this.infoText,
  });

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<({String label, String value})> rows,
    required String infoText,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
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
          child: FinanceConfirmDialog(
            title: title,
            subtitle: subtitle,
            rows: rows,
            infoText: infoText,
          ),
        ),
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24.sdpSpace),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              AppAssets.statusRequestSent,
              width: 64.sdpSize,
              height: 64.sdpSize,
            ),
            SizedBox(height: 16.sdpSpace),
            PText.heading3(
              title,
              fontWeight: FontWeight.w700,
              align: TextAlign.center,
            ),
            SizedBox(height: 4.sdpSpace),
            PText.subTitle(subtitle, fontColor: AppColors.textGrey),
            SizedBox(height: 16.sdpSpace),
            KeyValueDetailsCard(rows: rows, filled: true),
            SizedBox(height: 12.sdpSpace),
            FinanceInfoAlert(text: infoText),
            SizedBox(height: 16.sdpSpace),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Cancel',
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                SizedBox(width: 12.sdpSpace),
                Expanded(
                  child: PrimaryButton(
                    label: 'Confirm & Submit',
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}