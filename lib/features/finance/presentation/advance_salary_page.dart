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
import '../../../core/widgets/primary_button.dart';
import '../../../data/repositories/finance_repository.dart';
import '../widgets/finance_widgets.dart';
import 'advance_status_screen.dart';

class AdvanceSalaryPage extends StatefulWidget {
  const AdvanceSalaryPage({super.key});

  @override
  State<AdvanceSalaryPage> createState() => _AdvanceSalaryPageState();
}

class _AdvanceSalaryPageState extends State<AdvanceSalaryPage> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  static const _repayment = 'Full Deduction in upcoming salary';
  bool _canProceedCache = false;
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

  /// Rebuilds ONLY when the Next-button gate flips — never mid-keystroke.
  void _syncProceed() {
    final digits = _amount.text.replaceAll(RegExp(r'[^0-9]'), '');
    final can = digits.isNotEmpty &&
        (int.tryParse(digits) ?? 0) > 0 &&
        _reason.text.trim().isNotEmpty;
    if (can != _canProceedCache && mounted) {
      setState(() => _canProceedCache = can);
    }
  }

  bool get _canProceed => _canProceedCache;

  Future<void> _onNext() async {
    final amount = _amount.text.trim();
    final reason = _reason.text.trim();
    final confirmed = await FinanceConfirmDialog.show(
      context,
      title: 'Advance Request\nConfirmation ?',
      subtitle: 'Confirm Salary Advance',
      rows: [
        (label: 'Advance Amount', value: '₹$amount'),
        (label: 'Repayment option', value: _repayment),
        (label: 'Advance Reason', value: reason),
      ],
      infoText:
          'If approved, ₹$amount will be deducted from your upcoming salary.',
    );
    if (!confirmed || !mounted) return;
    setState(() => _submitting = true);
    try {
      final amountValue =
          int.tryParse(_amount.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      final created = await resolveFinanceRepository().createAdvance(
        amount: amountValue,
        reason: reason,
      );
      if (!mounted) return;
      await FinanceSuccessDialog.show(
        context,
        title: 'Advance\nRequest Sent',
        buttonText: 'View details',
        onAction: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AdvanceStatusScreen(requestId: created.id),
          ),
        ),
      );
    } catch (err) {
      if (mounted) {
        ToastHelper.show(
          context,
          mapError(err, fallback: 'Failed to submit advance request'),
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
      appBar: const CommonAppBar(
        title: 'Request Advance',
        subtitle: 'Salary Advance',
      ),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: ListView(
          padding: EdgeInsets.all(16.sdpSpace),
          children: [
            const FinanceInfoAlert(
              text:
                  'Salary advance will be deducted from your upcoming salary once approved.',
              backgroundColor: AppColors.statCell,
              iconColor: AppColors.primary,
              textColor: AppColors.textDark,
            ),
            SizedBox(height: 16.sdpSpace),
            _whiteCard(
              child: CommonTextField(
                controller: _amount,
                label: 'Advance Amount',
                hint: 'Enter amount',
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PText.medium('Repayment option'),
                  SizedBox(height: 6.sdpSpace),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.sdpSpace,
                      vertical: 6.sdpSpace,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.tanLight,
                      borderRadius: BorderRadius.circular(12.sdpRadius),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: RadioGroup<String>(
                      groupValue: _repayment,
                      onChanged: (_) {},
                      child: Row(
                        children: [
                          Radio<String>(
                            value: _repayment,
                            activeColor: AppColors.primary,
                          ),
                          Expanded(
                            child: PText.subTitle(
                              _repayment,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            _whiteCard(
              child: CommonTextField(
                controller: _reason,
                label: 'Advance Reason',
                hint: 'Enter reason for requesting advance',
                maxLines: 3,
              ),
            ),
            SizedBox(height: 24.sdpSpace),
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
