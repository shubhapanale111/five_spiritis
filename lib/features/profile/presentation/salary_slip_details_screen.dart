import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../finance/models/finance_models.dart';
import '../../finance/widgets/finance_widgets.dart';

/// Full breakdown of a single salary slip: header (slip number, period, net
/// salary, paid date) plus attendance / tasks / incentives / deductions /
/// welfare sections. Data-only route — the slip is passed in, no refetch.
class SalarySlipDetailsScreen extends StatelessWidget {
  final SalarySlip slip;
  const SalarySlipDetailsScreen({super.key, required this.slip});

  static String _date(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final d = DateTime.tryParse(raw);
    return d != null ? DateFormat('dd MMM yyyy').format(d) : raw;
  }

  static String _inr(num n) => FinanceRequest.inr(n.round());

  /// Indian grouping with up to 2 decimals (rates, per-due amounts).
  static String _inr2(num n) => '₹${NumberFormat('#,##,##0.##').format(n)}';

  static String _minutes(num m) {
    final total = m.round();
    final h = total ~/ 60;
    final min = total % 60;
    if (h == 0) return '$min min';
    return min == 0 ? '${h}h' : '${h}h ${min}min';
  }

  @override
  Widget build(BuildContext context) {
    final slip = this.slip;
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: const CommonAppBar(title: 'Salary Slip', subtitle: 'Details'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.all(16.sdpSpace),
          children: [
            _header(slip),
            SizedBox(height: 12.sdpSpace),
            if (slip.attendance.status.isNotEmpty) ...[
              KeyValueDetailsCard(
                title: 'Attendance',
                rows: _attendanceRows(slip.attendance),
              ),
              SizedBox(height: 12.sdpSpace),
            ],
            if (slip.tasks.status.isNotEmpty) ...[
              KeyValueDetailsCard(
                title: 'Tasks',
                rows: _tasksRows(slip.tasks),
              ),
              SizedBox(height: 12.sdpSpace),
            ],
            if (slip.incentive.status.isNotEmpty) ...[
              KeyValueDetailsCard(
                title: 'Incentives',
                rows: _incentiveRows(slip.incentive),
              ),
              SizedBox(height: 12.sdpSpace),
            ],
            KeyValueDetailsCard(
              title: 'Deductions',
              rows: _deductionRows(slip),
            ),
            if (slip.welfareItems.isNotEmpty) ...[
              SizedBox(height: 12.sdpSpace),
              KeyValueDetailsCard(
                title: 'Welfare',
                rows: _welfareRows(slip),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _header(SalarySlip slip) {
    final chipColor = slip.isPaid ? AppColors.success : AppColors.amber;
    final from = _date(slip.periodFrom);
    final to = _date(slip.periodTo);
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: PText.title(
                  slip.month.isEmpty
                      ? 'Salary Slip'
                      : 'Salary Slip For ${slip.month}',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.sdpSpace,
                  vertical: 4.sdpSpace,
                ),
                decoration: BoxDecoration(
                  color: chipColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20.sdpRadius),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6.sdpSize,
                      height: 6.sdpSize,
                      decoration: BoxDecoration(
                        color: chipColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6.sdpSpace),
                    PText.small(
                      slip.isPaid ? 'Paid' : 'Pending',
                      fontWeight: FontWeight.w600,
                      fontColor: chipColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (slip.slipNumber.isNotEmpty) ...[
            SizedBox(height: 4.sdpSpace),
            PText.small(slip.slipNumber, fontColor: AppColors.textGrey),
          ],
          if (from.isNotEmpty && to.isNotEmpty) ...[
            SizedBox(height: 4.sdpSpace),
            PText.small(
              'Period: $from - $to',
              fontColor: AppColors.textGrey,
            ),
          ],
          SizedBox(height: 8.sdpSpace),
          PText.heading3(_inr(slip.amount), fontWeight: FontWeight.w700),
          PText.small('Net Salary', fontColor: AppColors.textGrey),
          if (slip.dateLabel != null) ...[
            SizedBox(height: 8.sdpSpace),
            Row(
              children: [
                SvgPicture.asset(
                  AppAssets.calendar,
                  width: 20.sdpIcon,
                  height: 20.sdpIcon,
                ),
                SizedBox(width: 6.sdpSpace),
                PText.small(
                  '${slip.isPaid ? 'Paid' : 'Generated'} on ${slip.dateLabel}',
                  fontColor: AppColors.textGrey,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<({String label, String value})> _attendanceRows(SlipAttendance a) => [
        (label: 'Working Days', value: '${a.totalWorkingDays}'),
        (label: 'Present Days', value: '${a.presentDays}'),
        (label: 'Absent Days', value: '${a.absentDays}'),
        (label: 'Paid Leave Days', value: '${a.paidLeaveDays}'),
        (label: 'Payable Days', value: '${a.payableDays}'),
        (label: 'Per Hour Salary', value: _inr2(a.perHrSalary)),
        (label: 'Overtime', value: _minutes(a.overtimeMinutes)),
        (label: 'Time Deduction', value: _minutes(a.timeDeduction)),
        (label: 'Total Earning', value: _inr(a.totalEarning)),
        (label: 'Total Deduction', value: _inr(a.totalDeduction)),
        (label: 'Status', value: a.status),
      ];

  List<({String label, String value})> _tasksRows(SlipTasks t) => [
        (label: 'Total Dues', value: '${t.totalDue}'),
        (label: 'Per Due', value: _inr2(t.perDue)),
        (label: 'Total Deduction', value: _inr(t.totalDeduction)),
        (label: 'Status', value: t.status),
      ];

  List<({String label, String value})> _incentiveRows(SlipIncentive i) => [
        (label: 'Own Incentive', value: _inr(i.own)),
        (label: 'Branch Incentive', value: _inr(i.branch)),
        (label: 'Overtime Incentive', value: _inr(i.overtime)),
        (label: 'Total Incentive', value: _inr(i.total)),
        (label: 'Status', value: i.status),
      ];

  List<({String label, String value})> _deductionRows(SalarySlip slip) => [
        (label: 'Advance Deduction', value: _inr(slip.advance.amount)),
        if (slip.advance.status.isNotEmpty)
          (label: 'Advance Status', value: slip.advance.status),
        (label: 'Loan Deduction', value: _inr(slip.loan.amount)),
        if (slip.loan.status.isNotEmpty)
          (label: 'Loan Status', value: slip.loan.status),
      ];

  List<({String label, String value})> _welfareRows(SalarySlip slip) => [
        for (final w in slip.welfareItems)
          (
            label: w.name.isEmpty ? 'Welfare' : w.name,
            value: _inr(w.amount),
          ),
        if (slip.welfareStatus.isNotEmpty)
          (label: 'Status', value: slip.welfareStatus),
      ];
}
