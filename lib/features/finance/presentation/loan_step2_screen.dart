import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/common_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../models/finance_models.dart';
import '../widgets/finance_widgets.dart';
import 'loan_status_screen.dart';

/// Request Loan step 2 - deduction summary + reason (loan-request-form-step2).
/// No "Proof of Delivery" subtitle (earlier spec error - PNG has none).
class LoanStep2Screen extends StatefulWidget {
  final String amount;
  final String period;
  const LoanStep2Screen({
    super.key,
    required this.amount,
    required this.period,
  });

  @override
  State<LoanStep2Screen> createState() => _LoanStep2ScreenState();
}

class _LoanStep2ScreenState extends State<LoanStep2Screen> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  String get _monthly {
    final total =
        int.tryParse(widget.amount.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final months = int.tryParse(widget.period.split(' ').first) ?? 4;
    if (total == 0 || months == 0) return '₹0';
    return FinanceRequest.inr(total ~/ months);
  }

  Future<void> _onNext() async {
    final reason = _reason.text.trim().isEmpty
        ? 'Personal expenses'
        : _reason.text.trim();
    final confirmed = await showFinanceConfirm(
      context: context,
      title: 'Loan Request\nConfirmation ?',
      subtitle: 'Confirm Loan',
      rows: [
        (label: 'Loan Amount', value: '₹${widget.amount}'),
        (label: 'Repayment Period', value: widget.period),
        (label: 'Monthly Deduction', value: _monthly),
        // ponytail: "Loan Reson" typo is in Figma - matched intentionally.
        (label: 'Loan Reson', value: reason),
      ],
      infoText:
          'If approved, the monthly installment will be deducted from your salary according to the approved repayment schedule.',
    );
    if (!confirmed || !mounted) return;
    final created = MockFinanceRepository.instance.addLoan(
      amount: '₹${widget.amount}',
      period: widget.period,
      monthly: _monthly,
      reason: reason,
    );
    await showFinanceSuccess(
      context: context,
      title: 'Loan\nRequest Sent',
      buttonText: 'View details',
      onAction: () => Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => LoanStatusScreen(requestId: created.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: const CommonAppBar(title: 'Request Loan'),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: ListView(
          padding: EdgeInsets.all(16.sdpSpace),
          children: [
            const FinanceInfoAlert(
              text:
                  'Employee loans can be repaid through monthly salary deductions over the selected repayment period.',
            ),
            SizedBox(height: 16.sdpSpace),
            KeyValueDetailsCard(
              title: 'Monthly Deduction',
              rows: [
                (label: 'Loan Amount:', value: '₹${widget.amount}'),
                (label: 'Repayment Period:', value: widget.period),
                (label: 'Monthly Deduction:', value: _monthly),
              ],
            ),
            SizedBox(height: 16.sdpSpace),
            Container(
              padding: EdgeInsets.all(16.sdpSpace),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.sdpRadius),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: CommonTextField(
                controller: _reason,
                label: 'Loan Reason',
                hint: 'Enter reason for requesting loan',
                maxLines: 4,
              ),
            ),
            SizedBox(height: 8.sdpSpace),
            PText.small(
              'Monthly installment of $_monthly will be deducted for ${widget.period}.',
              fontColor: AppColors.textGrey,
              align: TextAlign.center,
            ),
            SizedBox(height: 16.sdpSpace),
            PrimaryButton(label: 'Next', onPressed: _onNext),
          ],
        ),
      ),
    );
  }
}
