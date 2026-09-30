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
      '₹${n.toString().replaceAllMapped(RegExp(r'(\d{1,2})(?=(\d{2})+(?!\d))'), (m) => '${m[1]},')}';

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
