import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/common_text_field.dart';
import '../../../core/widgets/floating_dropdown.dart';
import '../../../core/widgets/primary_button.dart';
import '../widgets/finance_widgets.dart';

const loanDurations = ['3 Months', '4 Months', '6 Months', '12 Months'];

/// Request Loan step 1 (loan-request-form-step1.png).
class LoanStep1Screen extends StatefulWidget {
  const LoanStep1Screen({super.key});

  @override
  State<LoanStep1Screen> createState() => _LoanStep1ScreenState();
}

class _LoanStep1ScreenState extends State<LoanStep1Screen> {
  final _amount = TextEditingController(text: '20,000');
  String? _duration;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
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
            _whiteCard(
              child: CommonTextField(
                controller: _amount,
                label: 'Loan Amount',
                hint: 'Enter loan amount',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                prefix: Padding(
                  padding: EdgeInsets.only(left: 12.sdpSpace),
                  child: PText.title(
                    '₹',
                    fontWeight: FontWeight.w700,
                    fontColor: AppColors.primary,
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            _whiteCard(
              child: FinanceDropdownField<String>(
                label: 'Repayment Period',
                hint: 'Select Loan Duration',
                value: _duration,
                selectedValue: _duration,
                items: [
                  for (final d in loanDurations)
                    FloatingDropdownItem(value: d, label: d),
                ],
                onSelected: (v) => setState(() => _duration = v),
              ),
            ),
            SizedBox(height: 24.sdpSpace),
            PrimaryButton(
              label: 'Next',
              enabled: _duration != null,
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.loanStep2,
                arguments: {'amount': _amount.text, 'period': _duration},
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _whiteCard({required Widget child}) => Container(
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
    child: child,
  );
}
