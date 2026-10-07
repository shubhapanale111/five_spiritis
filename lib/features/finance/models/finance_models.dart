// Finance module — models for Salary Advance / Loan requests.
// Data is fetched from the backend (see data/repositories/finance_repository.dart).
// `hollow` on TimelineEntry is UI-only styling, never persisted to the backend.

import 'package:intl/intl.dart';

import '../../../core/base/json_source.dart';

enum FinanceType { advance, loan }

enum FinanceStatus { pending, approved, rejected, cancel, closed }

extension FinanceStatusX on FinanceStatus {
  String get label => switch (this) {
    FinanceStatus.pending => 'Pending',
    FinanceStatus.approved => 'Approved',
    FinanceStatus.rejected => 'Rejected',
    FinanceStatus.cancel => 'Cancelled',
    FinanceStatus.closed => 'Closed',
  };

  static FinanceStatus? fromLabel(String? label) {
    for (final s in FinanceStatus.values) {
      if (s.label == label) return s;
    }
    return null;
  }
}

class RepaymentRow {
  final String month;
  final String deduction;
  final bool paid;

  const RepaymentRow({
    required this.month,
    required this.deduction,
    this.paid = false,
  });
}

class TimelineEntry {
  final String title;
  final String subtitle;
  final FinanceStatus status;
  final bool hollow;

  const TimelineEntry({
    required this.title,
    required this.subtitle,
    required this.status,
    this.hollow = false,
  });
}

/// Formats an ISO timestamp for the UI, e.g. `25 Aug 2026 at 9:30 AM`.
String _formatStamp(DateTime d) {
  final date = DateFormat('dd MMM yyyy').format(d);
  final time = DateFormat('h:mm a').format(d);
  return '$date at $time';
}

class FinanceRequest {
  final String id;
  final FinanceType type;
  final String amount;
  final String date;
  final String deduction; // advance: 'Next Salary'; loan: monthly amount
  final String? period; // loan only, e.g. '4 Months'
  final String reason;
  FinanceStatus status;
  final String comment;
  final List<RepaymentRow> schedule;
  final List<TimelineEntry>? apiTimeline;

  FinanceRequest({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.deduction,
    this.period,
    required this.reason,
    required this.status,
    this.comment = 'Please check and confirm',
    this.schedule = const [],
    this.apiTimeline,
  });

  int get paidCount => schedule.where((r) => r.paid).length;
  int get progressPc =>
      schedule.isEmpty ? 0 : ((paidCount / schedule.length) * 100).round();

  static String inr(int n) =>
      '₹${NumberFormat('#,##,###,###').format(n)}';

  String get paidAmount {
    if (schedule.isEmpty) return amount;
    final monthly =
        int.tryParse(
          schedule.first.deduction.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        0;
    return '${inr(monthly * paidCount)} / $amount';
  }

  List<TimelineEntry> get timeline {
    if (apiTimeline != null && apiTimeline!.isNotEmpty) {
      return apiTimeline!;
    }
    final stamp = date.isEmpty ? '' : '$date at 9:30 AM';
    final submitted = TimelineEntry(
      title: 'Request Submitted',
      subtitle: stamp,
      status: FinanceStatus.pending,
    );
    switch (status) {
      case FinanceStatus.pending:
        return [
          submitted,
          const TimelineEntry(
            title: 'Waiting for Admin Approval',
            subtitle: 'Pending',
            status: FinanceStatus.pending,
            hollow: true,
          ),
        ];
      case FinanceStatus.approved:
        return [
          submitted,
          TimelineEntry(
            title: 'Approved',
            subtitle: stamp,
            status: FinanceStatus.approved,
          ),
        ];
      case FinanceStatus.rejected:
        return [
          submitted,
          TimelineEntry(
            title: 'Rejected',
            subtitle: stamp,
            status: FinanceStatus.rejected,
          ),
        ];
      case FinanceStatus.cancel:
        return [
          submitted,
          TimelineEntry(
            title: 'Cancel',
            subtitle: stamp,
            status: FinanceStatus.cancel,
          ),
        ];
      case FinanceStatus.closed:
        return [
          submitted,
          TimelineEntry(
            title: 'Approved',
            subtitle: stamp,
            status: FinanceStatus.approved,
          ),
          TimelineEntry(
            title: 'Closed',
            subtitle: stamp,
            status: FinanceStatus.closed,
          ),
        ];
    }
  }

  /// Maps a backend salary-request document into this display model.
  /// Backend shape: { _id, requestId, employeeId, type: advance|loan, amount,
  /// reason, status: pending|approved|rejected|closed|cancelled, emiPeriod, emiAmount,
  /// schedule: [{month, deductionAmount, status: pending|paid}], adminNote,
  /// timeline: [{status, title, note, timestamp}], createdAt }.
  factory FinanceRequest.fromApi(Map<String, dynamic> raw) {
    final json = JsonSource(raw);

    final type = json.string('type', 'advance').toLowerCase() == 'loan'
        ? FinanceType.loan
        : FinanceType.advance;

    final amountValue = json.decimal('amount', 0).round();
    final amount = inr(amountValue);

    final createdAt = DateTime.tryParse(json.string('createdAt', ''));
    final date = createdAt != null
        ? DateFormat('dd MMM yyyy').format(createdAt)
        : '';

    final statusValue = json.string('status', 'pending').trim().toLowerCase();
    final status = _mapStatus(statusValue, json);

    final emiPeriod = json.integerOrNull('emiPeriod');
    final emiAmount = json.decimalOrNull('emiAmount');

    final scheduleSource = json.list('schedule');
    final schedule = <RepaymentRow>[
      for (final s in scheduleSource)
        RepaymentRow(
          month: s.string('month', ''),
          deduction: inr(s.decimal('deductionAmount', 0).round()),
          paid: s.string('status', 'pending') == 'paid',
        ),
    ];

    final deduction = type == FinanceType.advance
        ? 'Next Salary'
        : schedule.isNotEmpty
        ? schedule.first.deduction
        : (emiAmount != null ? inr(emiAmount.round()) : amount);

    final period = type == FinanceType.loan && emiPeriod != null
        ? '$emiPeriod ${emiPeriod == 1 ? 'Month' : 'Months'}'
        : null;

    final timelineSource = json.list('timeline');
    final apiTimeline = <TimelineEntry>[
      for (final t in timelineSource)
        () {
          final ts = DateTime.tryParse(t.string('timestamp', ''));
          final note = t.stringOrNull('note');
          final ft = _mapTimelineStatus(t.string('status', ''));
          final subtitle =
              (ts != null ? _formatStamp(ts) : '') +
              (note != null && note.isNotEmpty ? ' · $note' : '');
          return TimelineEntry(
            title: t.string('title', ft.label),
            subtitle: subtitle,
            status: ft,
          );
        }(),
    ];

    return FinanceRequest(
      id: json.string('requestId', json.string('_id', '')),
      type: type,
      amount: amount,
      date: date,
      deduction: deduction,
      period: period,
      reason: json.string('reason', ''),
      status: status,
      comment: json.stringOrNull('adminNote') ?? 'Please check and confirm',
      schedule: schedule,
      apiTimeline: apiTimeline,
    );
  }

  /// Backend status -> UI status. `closed` that was employee-cancelled maps to
  /// the `cancel` chip so the UI shows a Cancelled timeline.
  static FinanceStatus _mapStatus(String status, JsonSource json) {
    switch (status) {
      case 'approved':
        return FinanceStatus.approved;
      case 'rejected':
        return FinanceStatus.rejected;
      case 'cancelled':
        return FinanceStatus.cancel;
      case 'closed':
        final cancelled = json
            .list('timeline')
            .any((t) => t.string('status', '') == 'cancelled');
        return cancelled ? FinanceStatus.cancel : FinanceStatus.closed;
      case 'pending':
      default:
        return FinanceStatus.pending;
    }
  }

  static FinanceStatus _mapTimelineStatus(String status) {
    switch (status) {
      case 'approved':
        return FinanceStatus.approved;
      case 'rejected':
        return FinanceStatus.rejected;
      case 'closed':
        return FinanceStatus.closed;
      case 'cancelled':
        return FinanceStatus.cancel;
      case 'deducted':
        // Repayment milestone (EMI or advance recovered via salary slip).
        return FinanceStatus.closed;
      case 'submitted':
      default:
        return FinanceStatus.pending;
    }
  }
}

/// A monthly salary slip for the logged-in employee (Salary Slips tab).
/// Confirmed payload (2026-10-07): slips arrive in a bare `data` array with
/// `salaryPeriod: {month, year}`, `netSalary`, `status` (e.g. COMPLETED),
/// `createdAt`; the small fallback key lists absorb minor shape drift.
class SalarySlip {
  final String id;
  final String slipNumber; // e.g. SAL-202609-3B0A68
  final String month; // display label, e.g. 'September 2026'
  final String? periodFrom; // raw ISO date, e.g. 2026-09-01
  final String? periodTo;
  final int amount; // net pay
  final String status; // raw backend status
  final String? paidOn; // date string once the slip is paid
  final String? createdOn; // fallback date for unpaid slips
  final SlipAttendance attendance;
  final SlipTasks tasks;
  final SlipIncentive incentive;
  final List<SlipWelfareItem> welfareItems;
  final String welfareStatus;
  final SlipAdjustment advance;
  final SlipAdjustment loan;

  const SalarySlip({
    this.id = '',
    this.slipNumber = '',
    this.month = '',
    this.periodFrom,
    this.periodTo,
    this.amount = 0,
    this.status = 'pending',
    this.paidOn,
    this.createdOn,
    this.attendance = const SlipAttendance(),
    this.tasks = const SlipTasks(),
    this.incentive = const SlipIncentive(),
    this.welfareItems = const [],
    this.welfareStatus = '',
    this.advance = const SlipAdjustment(),
    this.loan = const SlipAdjustment(),
  });

  /// COMPLETED slips count as paid for the chip and footer label.
  bool get isPaid {
    final s = status.trim().toLowerCase();
    return s == 'paid' || s == 'completed';
  }

  /// Date shown in the card footer; null hides the row entirely.
  String? get dateLabel => paidOn ?? createdOn;

  factory SalarySlip.fromApi(Map<String, dynamic> raw) {
    final json = JsonSource(raw);

    num? firstNumber(List<String> keys) {
      for (final key in keys) {
        final value = json.decimalOrNull(key);
        if (value != null && value != 0) return value;
      }
      return null;
    }

    // ISO timestamps render as 'dd MMM yyyy'; anything else passes through.
    String? firstDate(List<String> keys) {
      for (final key in keys) {
        final value = json.stringOrNull(key);
        if (value == null || value.isEmpty) continue;
        final parsed = DateTime.tryParse(value);
        return parsed != null ? DateFormat('dd MMM yyyy').format(parsed) : value;
      }
      return null;
    }

    final period = json.objectOrEmpty('salaryPeriod');
    final monthNumber =
        period.integerOrNull('month') ?? json.integerOrNull('month');
    final year = period.integerOrNull('year') ?? json.integerOrNull('year');
    final monthLabel =
        monthNumber != null && monthNumber >= 1 && monthNumber <= 12
        ? '${_monthNames[monthNumber - 1]}${year != null ? ' $year' : ''}'
        : null;

    return SalarySlip(
      id: json.string('_id', json.string('id')),
      slipNumber: json.stringOrNull('salarySlipId') ?? '',
      month: monthLabel ?? '',
      periodFrom: period.stringOrNull('from'),
      periodTo: period.stringOrNull('to'),
      amount: firstNumber(['netSalary', 'netAmount', 'amount'])?.round() ?? 0,
      status: json.string('status', 'pending'),
      paidOn: firstDate(['paidOn', 'paidDate', 'paymentDate', 'paidAt']),
      createdOn: firstDate(['createdAt', 'generatedOn', 'generatedAt']),
      attendance: SlipAttendance.fromJson(json.objectOrEmpty('attendance')),
      tasks: SlipTasks.fromJson(json.objectOrEmpty('tasks')),
      incentive: SlipIncentive.fromJson(json.objectOrEmpty('incentive')),
      welfareItems: [
        for (final w in json.objectOrEmpty('welfare').list('items'))
          SlipWelfareItem.fromJson(w),
      ],
      welfareStatus: json.objectOrEmpty('welfare').string('welfareStatus'),
      advance: SlipAdjustment.fromJson(json.objectOrEmpty('advance')),
      loan: SlipAdjustment.fromJson(json.objectOrEmpty('loan')),
    );
  }

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
}

/// Breakdown sections of a [SalarySlip]; parsed defensively and consumed by
/// the slip details screen only.
class SlipAttendance {
  final int totalWorkingDays;
  final int presentDays;
  final int absentDays;
  final int paidLeaveDays;
  final int payableDays;
  final num totalEarning;
  final num totalDeduction;
  final num perHrSalary;
  final num timeDeduction; // minutes
  final num overtimeMinutes;
  final String status;

  const SlipAttendance({
    this.totalWorkingDays = 0,
    this.presentDays = 0,
    this.absentDays = 0,
    this.paidLeaveDays = 0,
    this.payableDays = 0,
    this.totalEarning = 0,
    this.totalDeduction = 0,
    this.perHrSalary = 0,
    this.timeDeduction = 0,
    this.overtimeMinutes = 0,
    this.status = '',
  });

  factory SlipAttendance.fromJson(JsonSource j) => SlipAttendance(
        totalWorkingDays: j.integer('totalWorkingDays'),
        presentDays: j.integer('presentDays'),
        absentDays: j.integer('absentDays'),
        paidLeaveDays: j.integer('paidLeaveDays'),
        payableDays: j.integer('payableDays'),
        totalEarning: j.decimal('totalEarning'),
        totalDeduction: j.decimal('totalDeduction'),
        perHrSalary: j.decimal('perHrSalary'),
        timeDeduction: j.decimal('timeDeduction'),
        overtimeMinutes: j.decimal('overtimeMinutes'),
        status: j.string('attendanceStatus'),
      );
}

class SlipTasks {
  final int totalDue;
  final num perDue;
  final num totalDeduction;
  final String status;

  const SlipTasks({
    this.totalDue = 0,
    this.perDue = 0,
    this.totalDeduction = 0,
    this.status = '',
  });

  factory SlipTasks.fromJson(JsonSource j) => SlipTasks(
        totalDue: j.integer('totalDue'),
        perDue: j.decimal('perDue'),
        totalDeduction: j.decimal('totalDeduction'),
        status: j.string('tasksStatus'),
      );
}

class SlipIncentive {
  final num own;
  final num branch;
  final num overtime;
  final num total;
  final String status;

  const SlipIncentive({
    this.own = 0,
    this.branch = 0,
    this.overtime = 0,
    this.total = 0,
    this.status = '',
  });

  factory SlipIncentive.fromJson(JsonSource j) => SlipIncentive(
        own: j.objectOrEmpty('ownIncentive').decimal('amount'),
        branch: j.objectOrEmpty('branchIncentive').decimal('amount'),
        overtime: j.objectOrEmpty('overtime').decimal('amount'),
        total: j.decimal('totalIncentiveAmount'),
        status: j.string('incentiveStatus'),
      );
}

class SlipWelfareItem {
  final String name;
  final num amount; // coverageAmount (additions) or amount (deductions)
  final String deductionType;

  const SlipWelfareItem({
    this.name = '',
    this.amount = 0,
    this.deductionType = '',
  });

  factory SlipWelfareItem.fromJson(JsonSource j) => SlipWelfareItem(
        name: j.string('name'),
        amount: j.decimal('coverageAmount', j.decimal('amount')),
        deductionType: j.string('deductionType'),
      );
}

/// Advance or loan deduction line on a slip.
class SlipAdjustment {
  final num amount;
  final String status;

  const SlipAdjustment({this.amount = 0, this.status = ''});

  factory SlipAdjustment.fromJson(JsonSource j) => SlipAdjustment(
        amount: j.decimal('deductionAmount'),
        status: j.string('advanceStatus', j.string('loanStatus')),
      );
}
