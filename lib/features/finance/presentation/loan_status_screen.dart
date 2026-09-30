import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/utils/toast_helper.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/repositories/finance_repository.dart';
import '../models/finance_models.dart';
import '../widgets/finance_widgets.dart';

class LoanStatusScreen extends StatefulWidget {
  final String requestId;
  const LoanStatusScreen({super.key, required this.requestId});

  @override
  State<LoanStatusScreen> createState() => _LoanStatusScreenState();
}

class _LoanStatusScreenState extends State<LoanStatusScreen> {
  FinanceRequest? _r;
  bool _loading = true;
  bool _cancelling = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
      });
    }
    try {
      final r = await resolveFinanceRepository().getById(widget.requestId);
      if (mounted) {
        setState(() => _r = r);
      }
    } catch (_) {
      // leave _r null -> "Request not found" state
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _onCancel(FinanceRequest r) async {
    final comment = await CancelRequestDialog.show(
      context,
      amount: r.amount,
      date: r.date,
    );
    if (comment == null || !mounted) return;
    if (mounted) {
      setState(() => _cancelling = true);
    }
    try {
      await resolveFinanceRepository().cancel(
        widget.requestId,
        reason: comment,
      );
      await _load();
      if (!mounted) return;
      await FinanceSuccessDialog.show(
        context,
        title: 'Request Cancelled\nsuccessfully',
        buttonText: 'Done',
        onAction: () {},
      );
    } catch (err) {
      if (mounted) {
        ToastHelper.show(
          context,
          mapError(err, fallback: 'Failed to cancel request'),
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _cancelling = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _r;
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.scaffold,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (r == null) {
      return const Scaffold(
        body: Center(child: Text('Request not found')),
      );
    }
    final pending = r.status == FinanceStatus.pending;
    final decided =
        r.status == FinanceStatus.approved ||
        r.status == FinanceStatus.closed;
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: const CommonAppBar(
        title: 'Loan Status',
        subtitle: 'Request Details',
      ),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: ListView(
          padding: EdgeInsets.all(16.sdpSpace),
          children: [
            StatusHeaderCard(
              status: r.status,
              title: switch (r.status) {
                FinanceStatus.pending => 'Pending',
                FinanceStatus.approved => 'Loan Approved',
                FinanceStatus.closed => 'Loan Approved',
                FinanceStatus.rejected => 'Loan Request',
                FinanceStatus.cancel => 'Request Cancel',
              },
              subtitle: switch (r.status) {
                FinanceStatus.pending => 'Your request is being reviewed',
                FinanceStatus.approved =>
                  'Your loan request has been approved',
                FinanceStatus.closed => 'Your loan request has been approved',
                FinanceStatus.rejected => 'Rejected',
                FinanceStatus.cancel => 'Cancel',
              },
            ),
            SizedBox(height: 16.sdpSpace),
            KeyValueDetailsCard(
              title: 'Request Details',
              rows: [
                (label: 'Request ID', value: r.id),
                (label: 'Requested Amount', value: r.amount),
                (label: 'Request Date', value: r.date),
                (label: 'Requested Period', value: r.period ?? '-'),
                (label: 'Monthly Deduction', value: r.deduction),
                (label: 'Loan Reason', value: r.reason),
              ],
            ),
            if (decided) ...[
              SizedBox(height: 16.sdpSpace),
              KeyValueDetailsCard(
                title: 'Status Details',
                rows: [
                  (label: 'Status', value: r.status.label),
                  (label: 'Comment', value: r.comment),
                ],
              ),
              SizedBox(height: 16.sdpSpace),
              RepaymentScheduleTable(rows: r.schedule),
              SizedBox(height: 16.sdpSpace),
              RepaymentProgressBar(request: r),
            ],
            SizedBox(height: 16.sdpSpace),
            StatusTimeline(items: r.timeline),
            if (pending) ...[
              SizedBox(height: 16.sdpSpace),
              const FinanceInfoAlert(
                text:
                    'Your loan request has been submitted and is waiting for admin approval.',
              ),
              SizedBox(height: 16.sdpSpace),
              PrimaryButton(
                label: 'Cancel Request',
                backgroundColor: AppColors.error,
                loading: _cancelling,
                onPressed: () => _onCancel(r),
              ),
            ],
            SizedBox(height: 16.sdpSpace),
          ],
        ),
      ),
    );
  }
}