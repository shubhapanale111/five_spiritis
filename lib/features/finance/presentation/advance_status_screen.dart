import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../models/finance_models.dart';
import '../widgets/finance_widgets.dart';

/// Advance status details - one screen parameterized by request status.
/// Covers advance-status-pending/approved/rejected/cancelled PNGs.
class AdvanceStatusScreen extends StatefulWidget {
  final String requestId;
  const AdvanceStatusScreen({super.key, required this.requestId});

  @override
  State<AdvanceStatusScreen> createState() => _AdvanceStatusScreenState();
}

class _AdvanceStatusScreenState extends State<AdvanceStatusScreen> {
  FinanceRequest? get _r =>
      MockFinanceRepository.instance.byId(widget.requestId);

  Future<void> _onCancel(FinanceRequest r) async {
    final comment = await showCancelRequestDialog(
      context: context,
      amount: r.amount,
      date: r.date,
    );
    if (comment == null || !mounted) return;
    MockFinanceRepository.instance.cancel(r, comment);
    setState(() {});
    await showFinanceSuccess(
      context: context,
      title: 'Request Cancelled\nsuccessfully',
      buttonText: 'Done',
      onAction: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = _r;
    if (r == null) {
      return const Scaffold(
        body: Center(child: Text('Request not found')),
      );
    }
    final pending = r.status == FinanceStatus.pending;
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: const CommonAppBar(
        title: 'Advance Status',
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
                FinanceStatus.approved => 'Advance Approved',
                FinanceStatus.rejected => 'Advance Request',
                FinanceStatus.cancel => 'Request Cancel',
                FinanceStatus.closed => 'Request Closed',
              },
              subtitle: switch (r.status) {
                FinanceStatus.pending => 'Your request is being reviewed',
                FinanceStatus.approved =>
                  'Your salary advance request has been approved.',
                FinanceStatus.rejected => 'Rejected',
                FinanceStatus.cancel => 'Cancel',
                FinanceStatus.closed => 'Closed',
              },
            ),
            SizedBox(height: 16.sdpSpace),
            KeyValueDetailsCard(
              title: 'Request Details',
              rows: [
                (label: 'Requested ID', value: r.id),
                (label: 'Requested Amount', value: r.amount),
                (label: 'Request Date', value: r.date),
                (label: 'Deduction', value: r.deduction),
                (label: 'Advance Reason', value: r.reason),
              ],
            ),
            if (!pending) ...[
              SizedBox(height: 16.sdpSpace),
              KeyValueDetailsCard(
                title: 'Status Details',
                rows: [
                  (label: 'Status', value: r.status.label),
                  (label: 'Comment', value: r.comment),
                ],
              ),
            ],
            SizedBox(height: 16.sdpSpace),
            StatusTimeline(items: r.timeline),
            if (pending) ...[
              SizedBox(height: 16.sdpSpace),
              const FinanceInfoAlert(
                text:
                    'Your salary advance request has been submitted and is waiting for admin approval.',
              ),
              SizedBox(height: 16.sdpSpace),
              PrimaryButton(
                label: 'Cancel Request',
                backgroundColor: AppColors.error,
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
