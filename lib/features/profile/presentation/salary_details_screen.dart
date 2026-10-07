import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/floating_dropdown.dart';
import '../../../core/widgets/no_data_widget.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/sticky_header_delegate.dart';
import '../../../data/repositories/finance_repository.dart';
import '../../finance/models/finance_models.dart';
import '../../finance/presentation/advance_status_screen.dart';
import '../../finance/presentation/loan_status_screen.dart';
import '../../finance/widgets/finance_widgets.dart';
import 'salary_slip_details_screen.dart';

class SalaryDetailsScreen extends StatefulWidget {
  const SalaryDetailsScreen({super.key});

  @override
  State<SalaryDetailsScreen> createState() => _SalaryDetailsScreenState();
}

class _SalaryDetailsScreenState extends State<SalaryDetailsScreen> {
  String _tab = 'Salary Slips';
  FinanceStatus? _statusFilter;
  final _statusFieldKey = GlobalKey();

  List<FinanceRequest> _requests = const [];
  bool _loading = true;
  String? _error;

  List<SalarySlip> _slips = const [];
  bool _slipsLoading = true;
  String? _slipsError;

  static const _tabs = ['Salary Slips', 'Advance', 'Loans'];

  /// Combined summary shown above the tabs on every tab, exactly as the
  /// original page laid it out.
  static const _summaryRows = [
    (label: 'Active Loan Amount', value: '₹15,000'),
    (label: 'Active Advance Amount', value: '₹0'),
    (label: 'Active Loan Monthly Deduction', value: '₹5,000'),
  ];

  List<FinanceRequest> get _filtered {
    var items = _requests.where(
      (r) => _tab == 'Advance'
          ? r.type == FinanceType.advance
          : r.type == FinanceType.loan,
    );
    if (_statusFilter != null) {
      items = items.where((r) => r.status == _statusFilter);
    }
    return items.toList();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
      });
    }
    try {
      final items = await resolveFinanceRepository().getMyRequests();
      if (mounted) {
        setState(() {
          _requests = items;
          _error = null;
        });
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _error = mapError(err, fallback: 'Failed to load requests');
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadSlips() async {
    if (mounted) setState(() => _slipsLoading = true);
    try {
      final slips = await resolveFinanceRepository().getMySalarySlips();
      if (mounted) {
        setState(() {
          _slips = slips;
          _slipsError = null;
        });
      }
    } catch (err) {
      if (mounted) {
        setState(
          () => _slipsError = mapError(
            err,
            fallback: 'Failed to load salary slips',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _slipsLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
    _loadSlips();
  }

  Future<void> _refresh() async {
    await Future.wait([_load(), _loadSlips()]);
  }

  void _openDetails(FinanceRequest r) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => r.type == FinanceType.advance
            ? AdvanceStatusScreen(requestId: r.id)
            : LoanStatusScreen(requestId: r.id),
      ),
    ).then((_) => _refresh());
  }

  void _openSlipDetails(SalarySlip slip) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SalarySlipDetailsScreen(slip: slip),
      ),
    );
  }

  void _showStatusDropdown() {
    final box =
        _statusFieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    FloatingDropdown.show<FinanceStatus?>(
      context: context,
      fieldRenderBox: box,
      items: [
        const FloatingDropdownItem(value: null, label: 'All'),
        for (final s in FinanceStatus.values)
          FloatingDropdownItem(value: s, label: s.label),
      ],
      selectedValue: _statusFilter,
      onSelected: (v) => setState(() => _statusFilter = v),
      forcePosition: DropdownForcePosition.bottom,
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;
    final action = _bottomAction();
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(title: AppStrings.salaryDetails),
      bottomNavigationBar: action == null
          ? null
          : Container(
              color: AppColors.scaffold,
              padding: EdgeInsets.fromLTRB(
                16.sdpSpace,
                8.sdpSpace,
                16.sdpSpace,
                16.sdpSpace,
              ),
              child: SafeArea(top: false, child: action),
            ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16.sdpSpace,
                  16.sdpSpace,
                  16.sdpSpace,
                  20.sdpSpace,
                ),
                child: _summaryCard(_summaryRows),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: StickyHeaderDelegate(
                height: 64,
                child: Container(
                  color: AppColors.scaffold,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.sdpSpace,
                    vertical: 12.sdpSpace,
                  ),
                  child: _filterRow(),
                ),
              ),
            ),
            if (_tab == 'Salary Slips')
              ..._slipSlivers()
            else if (items.isEmpty && _loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty && _error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.sdpSpace),
                        child: PText.subTitle(
                          _error!,
                          fontColor: AppColors.textGrey,
                          align: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: 12.sdpSpace),
                      GestureDetector(
                        onTap: _refresh,
                        child: PText.medium(
                          'Retry',
                          fontColor: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (items.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: NoDataWidget(
                    title: 'No requests',
                    subtitle: 'No requests found for this filter',
                    icon: Icons.receipt_long_outlined,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  16.sdpSpace,
                  4.sdpSpace,
                  16.sdpSpace,
                  16.sdpSpace,
                ),
                sliver: SliverList.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) => Padding(
                    padding: EdgeInsets.only(bottom: 12.sdpSpace),
                    child: _requestCard(items[i]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(List<({String label, String value})> rows) {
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
          PText.title('Summary Card', fontWeight: FontWeight.w700),
          SizedBox(height: 12.sdpSpace),
          for (var i = 0; i < rows.length; i++) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PText.subTitle(
                  rows[i].label,
                  fontColor: AppColors.textGrey,
                ),
                PText.subTitle(
                  rows[i].value,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
            if (i != rows.length - 1)
              Divider(height: 20.sdpSpace, color: AppColors.borderLight),
          ],
        ],
      ),
    );
  }

  Widget _filterRow() {
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++) ...[
                  if (i > 0) SizedBox(width: 8.sdpSpace),
                  _tabPill(_tabs[i]),
                ],
              ],
            ),
          ),
        ),
        if (_tab != 'Salary Slips') ...[
          SizedBox(width: 8.sdpSpace),
          GestureDetector(
            key: _statusFieldKey,
            onTap: _showStatusDropdown,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 12.sdpSpace,
                vertical: 8.sdpSpace,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.sdpRadius),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PText.medium(_statusFilter?.label ?? 'All'),
                  SizedBox(width: 4.sdpSpace),
                  SvgPicture.asset(
                    AppAssets.chevronDown,
                    width: 14.sdpIcon,
                    height: 14.sdpIcon,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _tabPill(String label) {
    final selected = _tab == label;
    return GestureDetector(
      onTap: () => setState(() => _tab = label),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16.sdpSpace,
          vertical: 8.sdpSpace,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20.sdpRadius),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: PText.medium(
          label,
          fontWeight: FontWeight.w600,
          fontColor: selected ? Colors.white : AppColors.textDark,
        ),
      ),
    );
  }

  /// Per-tab bottom action: nothing on Salary Slips, otherwise the matching
  /// request CTA. The default tab (Salary Slips) hides the bar entirely.
  Widget? _bottomAction() {
    if (_tab == 'Salary Slips') return null;
    final advance = _tab == 'Advance';
    return advance
        ? PrimaryButton(
            label: 'Request Salary Advance',
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.advanceSalary,
            ).then((_) => _refresh()),
          )
        : PrimaryButton(
            label: 'Request Loan',
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.advanceLoan,
            ).then((_) => _refresh()),
          );
  }

  List<Widget> _slipSlivers() {
    if (_slips.isEmpty && _slipsLoading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (_slips.isEmpty && _slipsError != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.sdpSpace),
                  child: PText.subTitle(
                    _slipsError!,
                    fontColor: AppColors.textGrey,
                    align: TextAlign.center,
                  ),
                ),
                SizedBox(height: 12.sdpSpace),
                GestureDetector(
                  onTap: _loadSlips,
                  child: PText.medium(
                    'Retry',
                    fontColor: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ];
    }
    if (_slips.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: NoDataWidget(
              title: 'No salary slips',
              subtitle: 'Your salary slips will appear here once generated.',
              icon: Icons.receipt_long_outlined,
            ),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          16.sdpSpace,
          16.sdpSpace,
          16.sdpSpace,
          16.sdpSpace,
        ),
        sliver: SliverList.builder(
          itemCount: _slips.length,
          itemBuilder: (_, i) => Padding(
            padding: EdgeInsets.only(bottom: 12.sdpSpace),
            child: _slipCard(_slips[i]),
          ),
        ),
      ),
    ];
  }

  Widget _slipCard(SalarySlip slip) {
    final chipColor = slip.isPaid ? AppColors.success : AppColors.amber;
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
              PText.title(
                slip.month.isEmpty
                    ? 'Salary Slip'
                    : 'Salary Slip For ${slip.month}',
                fontWeight: FontWeight.w700,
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
          if (slip.amount > 0) ...[
            SizedBox(height: 6.sdpSpace),
            PText.heading3(
              FinanceRequest.inr(slip.amount),
              fontWeight: FontWeight.w700,
            ),
          ],
          SizedBox(height: 8.sdpSpace),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (slip.dateLabel != null)
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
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
                )
              else
                const SizedBox.shrink(),
              GestureDetector(
                onTap: () => _openSlipDetails(slip),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.sdpSpace,
                    vertical: 6.sdpSpace,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20.sdpRadius),
                  ),
                  child: PText.small(
                    'View Details',
                    fontWeight: FontWeight.w600,
                    fontColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _requestCard(FinanceRequest r) {
    // ponytail: PNG labels approved loans 'Active'; enum has no Active value.
    final approved = r.status == FinanceStatus.approved;
    final label = (r.type == FinanceType.loan && approved)
        ? 'Active'
        : r.status.label;
    final c = financeStatusColor(r.status);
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
              PText.title(
                r.type == FinanceType.advance ? 'Salary Advance' : 'Loan',
                fontWeight: FontWeight.w700,
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.sdpSpace,
                  vertical: 4.sdpSpace,
                ),
                decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20.sdpRadius),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6.sdpSize,
                      height: 6.sdpSize,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6.sdpSpace),
                    PText.small(
                      label,
                      fontWeight: FontWeight.w600,
                      fontColor: c,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 6.sdpSpace),
          PText.heading3(r.amount, fontWeight: FontWeight.w700),
          SizedBox(height: 8.sdpSpace),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    AppAssets.calendar,
                    width: 20.sdpIcon,
                    height: 20.sdpIcon,
                  ),
                  SizedBox(width: 6.sdpSpace),
                  PText.small(r.date, fontColor: AppColors.textGrey),
                ],
              ),
              GestureDetector(
                onTap: () => _openDetails(r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.sdpSpace,
                    vertical: 6.sdpSpace,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20.sdpRadius),
                  ),
                  child: PText.small(
                    'View Details',
                    fontWeight: FontWeight.w600,
                    fontColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
