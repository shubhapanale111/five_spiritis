import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/common_text_field.dart';
import '../../../core/widgets/floating_dropdown.dart';
import '../../../core/widgets/primary_button.dart';
import '../models/finance_models.dart';
import '../widgets/finance_widgets.dart';
import 'advance_status_screen.dart';

/// Request Advance form (spec inferred - see my-requests-list.txt appendix).
class AdvanceFormScreen extends StatefulWidget {
  const AdvanceFormScreen({super.key});

  @override
  State<AdvanceFormScreen> createState() => _AdvanceFormScreenState();
}

class _AdvanceFormScreenState extends State<AdvanceFormScreen> {
  final _amount = TextEditingController(text: '1,500');
  final _reason = TextEditingController();
  String _deduction = 'Next Salary';

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _onNext() async {
    final amount = _amount.text.trim().isEmpty ? '1,500' : _amount.text.trim();
    final reason = _reason.text.trim().isEmpty
        ? 'Medical Expense'
        : _reason.text.trim();
    final confirmed = await showFinanceConfirm(
      context: context,
      title: 'Advance Request\nConfirmation ?',
      subtitle: 'Confirm Salary Advance',
      rows: [
        (label: 'Requested Amount', value: '₹$amount'),
        (label: 'Deduction', value: _deduction),
        (label: 'Advance Reason', value: reason),
      ],
      infoText:
          'If approved, ₹$amount will be deducted from your upcoming salary.',
    );
    if (!confirmed || !mounted) return;
    final created = MockFinanceRepository.instance.addAdvance(
      amount: '₹$amount',
      reason: reason,
    );
    await showFinanceSuccess(
      context: context,
      title: 'Advance\nRequest Sent',
      buttonText: 'View details',
      onAction: () => Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AdvanceStatusScreen(requestId: created.id),
        ),
      ),
    );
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
            ),
            SizedBox(height: 16.sdpSpace),
            _whiteCard(
              child: CommonTextField(
                controller: _amount,
                label: 'Requested Amount',
                hint: 'Enter amount',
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
                label: 'Deduction',
                hint: 'Select deduction',
                value: _deduction,
                selectedValue: _deduction,
                items: const [
                  FloatingDropdownItem(
                    value: 'Next Salary',
                    label: 'Next Salary',
                  ),
                ],
                onSelected: (v) => setState(() => _deduction = v),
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
            SizedBox(height: 16.sdpSpace),
            KeyValueDetailsCard(
              title: 'Request Summary',
              rows: [
                (label: 'Requested Amount', value: '₹${_amount.text}'),
                (label: 'Deduction', value: _deduction),
              ],
            ),
            SizedBox(height: 24.sdpSpace),
            PrimaryButton(label: 'Next', onPressed: _onNext),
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
