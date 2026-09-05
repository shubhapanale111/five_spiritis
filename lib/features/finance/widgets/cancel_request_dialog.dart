import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import 'finance_widgets.dart';

/// Cancel dialog with comment field. Returns comment, or null if dismissed.
class CancelRequestDialog extends StatefulWidget {
  final String amount;
  final String date;

  const CancelRequestDialog({
    super.key,
    required this.amount,
    required this.date,
  });

  static Future<String?> show(
    BuildContext context, {
    required String amount,
    required String date,
  }) {
    return showDialog<String>(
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
          child: CancelRequestDialog(amount: amount, date: date),
        ),
      ),
    );
  }

  @override
  State<CancelRequestDialog> createState() => _CancelRequestDialogState();
}

class _CancelRequestDialogState extends State<CancelRequestDialog> {
  final TextEditingController _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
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
            PText.heading3('Cancel Request?', fontWeight: FontWeight.w700),
            SizedBox(height: 4.sdpSpace),
            PText.subTitle(
              'Are you sure you want to cancel this salary advance request?',
              fontColor: AppColors.textGrey,
              align: TextAlign.center,
            ),
            SizedBox(height: 16.sdpSpace),
            KeyValueDetailsCard(
              filled: true,
              rows: [
                (label: 'Requested Amount', value: widget.amount),
                (label: 'Request Date', value: widget.date),
              ],
            ),
            SizedBox(height: 12.sdpSpace),
            CommonTextField(
              controller: _comment,
              label: 'Comment',
              hint: 'Enter reason for cancel',
              maxLines: 3,
            ),
            SizedBox(height: 16.sdpSpace),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Cancel',
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                SizedBox(width: 12.sdpSpace),
                Expanded(
                  child: PrimaryButton(
                    label: 'Confirm & Submit',
                    onPressed: () => Navigator.pop(context, _comment.text),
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