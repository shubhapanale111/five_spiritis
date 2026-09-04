// Finance module data (simulation only, no API).
// Statuses mirror status-filter-options: All/Pending/Approved/Rejected/Cancel/Closed.

enum FinanceType { advance, loan }

enum FinanceStatus { pending, approved, rejected, cancel, closed }

extension FinanceStatusX on FinanceStatus {
  String get label => switch (this) {
    FinanceStatus.pending => 'Pending',
    FinanceStatus.approved => 'Approved',
    FinanceStatus.rejected => 'Rejected',
    FinanceStatus.cancel => 'Cancel',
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
  });

  int get paidCount => schedule.where((r) => r.paid).length;
  int get progressPc => schedule.isEmpty
      ? 0
      : ((paidCount / schedule.length) * 100).round();

  static String inr(int n) => '₹${n.toString().replaceAllMapped(
    RegExp(r'(\d{1,2})(?=(\d{2})+(?!\d))'),
    (m) => '${m[1]},',
  )}';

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
    const stamp = '25 Aug 2026 at 9:30 AM';
    final submitted = const TimelineEntry(
      title: 'Request Submitted',
      subtitle: stamp,
      status: FinanceStatus.pending,
    );
    switch (status) {
      case FinanceStatus.pending:
        return [
          submitted,
          TimelineEntry(
            title: type == FinanceType.advance
                ? 'Waiting for Admin Approval'
                : 'Waiting for Admin Approval',
            subtitle: 'Pending',
            status: FinanceStatus.pending,
            hollow: true,
          ),
        ];
      case FinanceStatus.approved:
        return [
          submitted,
          const TimelineEntry(
            title: 'Approved',
            subtitle: stamp,
            status: FinanceStatus.approved,
          ),
        ];
      case FinanceStatus.rejected:
        return [
          submitted,
          const TimelineEntry(
            title: 'Rejected',
            subtitle: stamp,
            status: FinanceStatus.rejected,
          ),
        ];
      case FinanceStatus.cancel:
        return [
          submitted,
          const TimelineEntry(
            title: 'Cancel',
            subtitle: stamp,
            status: FinanceStatus.cancel,
          ),
        ];
      case FinanceStatus.closed:
        return [
          submitted,
          const TimelineEntry(
            title: 'Approved',
            subtitle: stamp,
            status: FinanceStatus.approved,
          ),
          const TimelineEntry(
            title: 'Closed',
            subtitle: stamp,
            status: FinanceStatus.closed,
          ),
        ];
    }
  }
}

/// In-memory store shared across finance routes (simulation).
class MockFinanceRepository {
  MockFinanceRepository._();
  static final MockFinanceRepository instance = MockFinanceRepository._();

  final List<FinanceRequest> _items = [
    FinanceRequest(
      id: '#526',
      type: FinanceType.advance,
      amount: '₹1,500',
      date: '25 Aug 2026',
      deduction: 'Next Salary',
      reason: 'Medical Expense',
      status: FinanceStatus.pending,
    ),
    FinanceRequest(
      id: '#525',
      type: FinanceType.advance,
      amount: '₹2,000',
      date: '20 Aug 2026',
      deduction: 'Next Salary',
      reason: 'Travel',
      status: FinanceStatus.approved,
    ),
    FinanceRequest(
      id: '#524',
      type: FinanceType.advance,
      amount: '₹1,000',
      date: '12 Aug 2026',
      deduction: 'Next Salary',
      reason: 'Personal',
      status: FinanceStatus.rejected,
      comment: 'Insufficient eligibility',
    ),
    FinanceRequest(
      id: '#527',
      type: FinanceType.loan,
      amount: '₹20,000',
      date: '25 Aug 2026',
      deduction: '₹5,000',
      period: '4 Months',
      reason: 'Personal expenses',
      status: FinanceStatus.pending,
    ),
    FinanceRequest(
      id: '#520',
      type: FinanceType.loan,
      amount: '₹20,000',
      date: '25 Jul 2026',
      deduction: '₹5,000',
      period: '4 Months',
      reason: 'Personal expenses',
      status: FinanceStatus.approved,
      schedule: const [
        RepaymentRow(month: 'Aug 2026', deduction: '₹5,000', paid: true),
        RepaymentRow(month: 'Sep 2026', deduction: '₹5,000'),
        RepaymentRow(month: 'Oct 2026', deduction: '₹5,000'),
        RepaymentRow(month: 'Nov 2026', deduction: '₹5,000'),
      ],
    ),
    FinanceRequest(
      id: '#518',
      type: FinanceType.loan,
      amount: '₹20,000',
      date: '25 May 2026',
      deduction: '₹5,000',
      period: '4 Months',
      reason: 'Personal expenses',
      status: FinanceStatus.closed,
      schedule: const [
        RepaymentRow(month: 'May 2026', deduction: '₹5,000', paid: true),
        RepaymentRow(month: 'Jun 2026', deduction: '₹5,000', paid: true),
        RepaymentRow(month: 'Jul 2026', deduction: '₹5,000', paid: true),
        RepaymentRow(month: 'Aug 2026', deduction: '₹5,000', paid: true),
      ],
    ),
    FinanceRequest(
      id: '#519',
      type: FinanceType.advance,
      amount: '₹800',
      date: '02 Aug 2026',
      deduction: 'Next Salary',
      reason: 'Not required now',
      status: FinanceStatus.cancel,
      comment: 'Not required now',
    ),
  ];

  List<FinanceRequest> all() => List.unmodifiable(_items);

  FinanceRequest? byId(String id) {
    for (final r in _items) {
      if (r.id == id) return r;
    }
    return null;
  }

  FinanceRequest addAdvance({required String amount, required String reason}) {
    final r = FinanceRequest(
      id: '#${528 + _items.length}',
      type: FinanceType.advance,
      amount: amount,
      date: '25 Aug 2026',
      deduction: 'Next Salary',
      reason: reason,
      status: FinanceStatus.pending,
    );
    _items.insert(0, r);
    return r;
  }

  FinanceRequest addLoan({
    required String amount,
    required String period,
    required String monthly,
    required String reason,
  }) {
    final months = int.tryParse(period.split(' ').first) ?? 4;
    const names = [
      'Aug 2026',
      'Sep 2026',
      'Oct 2026',
      'Nov 2026',
      'Dec 2026',
      'Jan 2027',
      'Feb 2027',
      'Mar 2027',
      'Apr 2027',
      'May 2027',
      'Jun 2027',
      'Jul 2027',
    ];
    final count = months.clamp(1, 12);
    final r = FinanceRequest(
      id: '#${528 + _items.length}',
      type: FinanceType.loan,
      amount: amount,
      date: '25 Aug 2026',
      deduction: monthly,
      period: period,
      reason: reason,
      status: FinanceStatus.pending,
      schedule: [
        for (var i = 0; i < count; i++)
          RepaymentRow(month: names[i], deduction: monthly),
      ],
    );
    _items.insert(0, r);
    return r;
  }

  void cancel(FinanceRequest r, String comment) {
    r.status = FinanceStatus.cancel;
  }
}
