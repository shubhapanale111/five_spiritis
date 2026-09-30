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

class SalaryDetailsScreen extends StatefulWidget {
  const SalaryDetailsScreen({super.key});

  @override
  State<SalaryDetailsScreen> createState() => _SalaryDetailsScreenState();
}

class _SalaryDetailsScreenState extends State<SalaryDetailsScreen> {
  String _typeTab = 'All';
  FinanceStatus? _statusFilter;
  final _statusFieldKey = GlobalKey();

  List<FinanceRequest> _requests = const [];
  bool _loading = true;
  String? _error;

  static const _summaryRows = [
    (label: 'Active Loan Amount', value: '₹15,000'),
    (label: 'Active Advance Amount', value: '₹0'),
    (label: 'Active Loan Monthly Deduction', value: '₹5,000'),
  ];

  List<FinanceRequest> get _filtered {
    var items = _requests;
    if (_typeTab == 'Advance') {
      items = items.where((r) => r.type == FinanceType.advance).toList();
    } else if (_typeTab == 'Loan') {
      items = items.where((r) => r.type == FinanceType.loan).toList();
    }
    if (_statusFilter != null) {
      items = items.where((r) => r.status == _statusFilter).toList();
    }
    return items;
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _refresh() async {
    await _load();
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
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(title: AppStrings.salaryDetails),
      bottomNavigationBar: Container(
        color: AppColors.scaffold,
        padding: EdgeInsets.fromLTRB(
          16.sdpSpace,
          8.sdpSpace,
          16.sdpSpace,
          16.sdpSpace,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                label: 'Request Salary Advance',
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.advanceSalary,
                ).then((_) => _refresh()),
              ),
              SizedBox(height: 12.sdpSpace),
              SecondaryButton(
                label: 'Request Loan',
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.advanceLoan,
                ).then((_) => _refresh()),
              ),
            ],
          ),
        ),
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
                child: _summaryCard(),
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
            if (items.isEmpty && _loading)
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

  Widget _summaryCard() {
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
          for (var i = 0; i < _summaryRows.length; i++) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PText.subTitle(
                  _summaryRows[i].label,
                  fontColor: AppColors.textGrey,
                ),
                PText.subTitle(
                  _summaryRows[i].value,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
            if (i != _summaryRows.length - 1)
              Divider(height: 20.sdpSpace, color: AppColors.borderLight),
          ],
        ],
      ),
    );
  }

  Widget _filterRow() {
    return Row(
      children: [
        _filterPill('All'),
        SizedBox(width: 8.sdpSpace),
        _filterPill('Advance'),
        SizedBox(width: 8.sdpSpace),
        _filterPill('Loan'),
        const Spacer(),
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
    );
  }

  Widget _filterPill(String label) {
    final selected = _typeTab == label;
    return GestureDetector(
      onTap: () => setState(() => _typeTab = label),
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
