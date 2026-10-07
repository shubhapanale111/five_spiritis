import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/utils/toast_helper.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/common_text_field.dart';
import '../../../core/widgets/floating_dropdown.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/repositories/finance_repository.dart';
import '../models/finance_models.dart';
import '../widgets/finance_widgets.dart';
import 'loan_status_screen.dart';

const loanDurations = [
  '1 Month',
  '2 Months',
  '3 Months',
  '4 Months',
  '6 Months',
  '12 Months',
];

class AdvanceLoanPage extends StatefulWidget {
  const AdvanceLoanPage({super.key});

  @override
  State<AdvanceLoanPage> createState() => _AdvanceLoanPageState();
}

class _AdvanceLoanPageState extends State<AdvanceLoanPage> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  String? _duration;
  bool _canProceedCache = false;
  bool _hasAmountCache = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _amount.addListener(_syncProceed);
    _reason.addListener(_syncProceed);
  }

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  /// Rebuilds ONLY when a derived gate flips (the Next-button gate or the
  /// amount-locked duration dropdown) — never mid-keystroke.
  void _syncProceed() {
    final digits = _amount.text.replaceAll(RegExp(r'[^0-9]'), '');
    final hasAmount = digits.isNotEmpty && (int.tryParse(digits) ?? 0) > 0;
    final can =
        hasAmount && _duration != null && _reason.text.trim().isNotEmpty;
    if ((can != _canProceedCache || hasAmount != _hasAmountCache) && mounted) {
      setState(() {
        _canProceedCache = can;
        _hasAmountCache = hasAmount;
      });
    }
  }

  bool get _canProceed => _canProceedCache;

  /// The repayment-period dropdown stays locked until an amount is entered.
  bool get _hasAmount => _hasAmountCache;

  int get _total =>
      int.tryParse(_amount.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  int get _months =>
      int.tryParse((_duration ?? '').split(' ').first) ?? 0;

  String get _monthly {
    if (_total == 0 || _months == 0) return '–';
    return FinanceRequest.inr(_total ~/ _months);
  }

  Future<void> _onNext() async {
    final amount = _amount.text.trim();
    final reason = _reason.text.trim();
    final confirmed = await FinanceConfirmDialog.show(
      context,
      title: 'Loan Request\nConfirmation ?',
      subtitle: 'Confirm Loan',
      rows: [
        (label: 'Loan Amount', value: '₹$amount'),
        (label: 'Repayment Period', value: _duration!),
        (label: 'Monthly Deduction', value: _monthly),
        (label: 'Loan Reason', value: reason),
      ],
      infoText:
          'If approved, the monthly installment will be deducted from your salary according to the approved repayment schedule.',
    );
    if (!confirmed || !mounted) return;
    setState(() => _submitting = true);
    try {
      final amountValue =
          int.tryParse(_amount.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      final created = await resolveFinanceRepository().createLoan(
        amount: amountValue,
        emiPeriod: _months,
        reason: reason,
      );
      if (!mounted) return;
      await FinanceSuccessDialog.show(
        context,
        title: 'Loan\nRequest Sent',
        buttonText: 'View details',
        onAction: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => LoanStatusScreen(requestId: created.id),
          ),
        ),
      );
    } catch (err) {
      if (mounted) {
        ToastHelper.show(
          context,
          mapError(err, fallback: 'Failed to submit loan request'),
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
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
              backgroundColor: AppColors.statCell,
              iconColor: AppColors.primary,
              textColor: AppColors.textDark,
            ),
            SizedBox(height: 16.sdpSpace),
            _whiteCard(
              child: CommonTextField(
                controller: _amount,
                label: 'Loan Amount',
                hint: 'Enter loan amount',
                keyboardType: TextInputType.number,
                inputFormatters: [InrAmountFormatter()],
                prefixText: '₹ ',
                prefixStyle: AppFont.of(
                  AppFontLevel.subTitle,
                  color: AppColors.primary,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            _whiteCard(
              child: FinanceDropdownField<String>(
                label: 'Repayment Period',
                hint: 'Select Loan Duration',
                enabled: _hasAmount,
                value: _duration,
                selectedValue: _duration,
                items: [
                  for (final d in loanDurations)
                    FloatingDropdownItem(value: d, label: d),
                ],
                onSelected: (v) {
                  _duration = v;
                  _syncProceed();
                  // ponytail: unconditional repaint — gate may not flip
                  // (e.g. amount still empty) but the field must reflect.
                  if (mounted) setState(() {});
                },
              ),
            ),
            // The deduction card only appears once a repayment period is
            // chosen — no monthly math is shown before that.
            if (_duration != null) ...[
              SizedBox(height: 16.sdpSpace),
              KeyValueDetailsCard(
                title: 'Monthly Deduction',
                rows: [
                  (
                    label: 'Loan Amount:',
                    value: _total == 0 ? '–' : '₹${_amount.text.trim()}',
                  ),
                  (label: 'Repayment Period:', value: _duration ?? '–'),
                  (label: 'Monthly Deduction:', value: _monthly),
                ],
              ),
            ],
            SizedBox(height: 16.sdpSpace),
            _whiteCard(
              child: CommonTextField(
                controller: _reason,
                label: 'Loan Reason',
                hint: 'Enter reason for requesting loan',
                maxLines: 4,
              ),
            ),
            if (_total > 0 && _months > 0) ...[
              SizedBox(height: 8.sdpSpace),
              PText.small(
                'Monthly installment of $_monthly will be deducted for $_duration.',
                fontColor: AppColors.textGrey,
                align: TextAlign.center,
              ),
            ],
            SizedBox(height: 16.sdpSpace),
            PrimaryButton(
              label: 'Next',
              enabled: _canProceed,
              loading: _submitting,
              onPressed: _onNext,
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
