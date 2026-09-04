import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/floating_dropdown.dart';
import '../../../core/widgets/no_data_widget.dart';
import '../../../core/widgets/sticky_header_delegate.dart';
import '../bloc/sale_cart_bloc.dart';
import '../models/mock_catalog.dart';
import '../models/sale_models.dart';

class SalesTab extends StatefulWidget {
  const SalesTab({super.key});

  @override
  State<SalesTab> createState() => _SalesTabState();
}

class _SalesTabState extends State<SalesTab> {
  late final ScrollController _scrollController;
  List<SaleEntry> _entries = [];
  bool _loadingMore = false;
  String _selectedPeriod = 'Today';
  final _periodFieldKey = GlobalKey();

  List<String> get _periodOptions {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final now = DateTime.now();
    String m(int idx) => months[(idx % 12 + 12) % 12];
    return [
      'Today',
      'This Week',
      m(now.month - 1),
      m(now.month - 2),
      m(now.month - 3),
    ];
  }

  void _showPeriodDropdown() {
    final box =
        _periodFieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    FloatingDropdown.show<String>(
      context: context,
      fieldRenderBox: box,
      items: _periodOptions
          .map((o) => FloatingDropdownItem(value: o, label: o))
          .toList(),
      selectedValue: _selectedPeriod,
      onSelected: (val) {
        setState(() {
          _selectedPeriod = val;
          _updateEntries();
        });
      },
      forcePosition: DropdownForcePosition.bottom,
    );
  }

  @override
  void initState() {
    super.initState();
    _updateEntries();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _updateEntries() {
    final filtered = MockCatalog.instance.salesByPeriod(_selectedPeriod);
    _entries = List.of(filtered);
    // Only append mock entries for Today and This Week
    if (_selectedPeriod == 'Today' || _selectedPeriod == 'This Week') {
      _appendMockEntries(10);
    }
  }

  void _appendMockEntries(int count) {
    final products = MockCatalog.instance.products;
    final base = _entries.length;
    for (int i = 0; i < count; i++) {
      final p = products[(base + i) % products.length];
      _entries.add(
        SaleEntry(
          productName: '${p.name} \u2022 750ml',
          category: p.category,
          brand: p.brand,
          type: (base + i) % 2 == 0
              ? SaleEntryType.branch
              : SaleEntryType.single,
          saleAmount: p.price,
          incentive: (p.price * 0.04).round(),
          dateTime: DateTime.now().subtract(Duration(hours: i)),
          quantity: (i % 3) + 1,
        ),
      );
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _loadingMore) return;
    if (_scrollController.position.extentAfter < 400) {
      setState(() {
        _loadingMore = true;
        _appendMockEntries(10);
        _loadingMore = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: StickyHeaderDelegate(
            height: MediaQuery.of(context).size.height * 0.12,
            child: Container(
              color: AppColors.scaffold,
              padding: EdgeInsets.fromLTRB(
                16.sdpSpace,
                40.sdpSize,
                16.sdpSpace,
                12.sdpSpace,
              ),
              child: _header(context),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _searchBar(context),
                SizedBox(height: 16.sdpSpace),
                _statsGrid(),
                SizedBox(height: 20.sdpSpace),
                PText.title(
                  _selectedPeriod == 'Today'
                      ? AppStrings.todaysSale
                      : '$_selectedPeriod Sales',
                  fontWeight: FontWeight.w700,
                ),
                SizedBox(height: 12.sdpSpace),
              ],
            ),
          ),
        ),
        if (_entries.isEmpty)
          const SliverToBoxAdapter(
            child: NoDataWidget(
              title: 'No sales data',
              subtitle: 'No sales recorded for this period',
              icon: Icons.receipt_long_outlined,
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
            sliver: SliverList.builder(
              itemCount: _entries.length,
              itemBuilder: (_, i) => Padding(
                padding: EdgeInsets.only(bottom: 12.sdpSpace),
                child: _saleCard(_entries[i]),
              ),
            ),
          ),
        if (_loadingMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          ),
        SliverToBoxAdapter(child: SizedBox(height: 16.sdpSpace)),
      ],
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        const PText.heading3(AppStrings.sales, fontWeight: FontWeight.w700),
        const Spacer(),
        GestureDetector(
          key: _periodFieldKey,
          onTap: _showPeriodDropdown,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 12.sdpSpace,
              vertical: 10.sdpSpace,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.sdpRadius),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PText.medium(_selectedPeriod),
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
        SizedBox(width: 8.sdpSpace),
        GestureDetector(
          onTap: () =>
              Navigator.pushNamed(context, AppRoutes.productSalesEntry),
          child: BlocBuilder<SaleCartBloc, CartState>(
            builder: (_, state) => Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 40.sdpSize,
                  height: 40.sdpSize,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    size: 20,
                    color: AppColors.textDark,
                  ),
                ),
                if (state.totalItems > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 5.sdpSpace,
                        vertical: 2.sdpSpace,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: PText.extraSmall(
                        '${state.totalItems}',
                        fontColor: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(width: 8.sdpSpace),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
          child: SvgPicture.asset(
            AppAssets.bell,
            width: 40.sdpSize,
            height: 40.sdpSize,
          ),
        ),
      ],
    );
  }

  Widget _searchBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12.sdpSpace,
        vertical: 10.sdpSpace,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sdpRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.searchProduct),
              child: Row(
                children: [
                  SvgPicture.asset(
                    AppAssets.search,
                    width: 18.sdpIcon,
                    height: 18.sdpIcon,
                    colorFilter: const ColorFilter.mode(
                      AppColors.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                  SizedBox(width: 8.sdpSpace),
                  const PText.medium(
                    AppStrings.searchProductHint,
                    fontColor: AppColors.caption,
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final code =
                  await Navigator.pushNamed(context, AppRoutes.scanBarcode)
                      as String?;
              if (code != null && code.isNotEmpty && context.mounted)
                Navigator.pushNamed(
                  context,
                  AppRoutes.searchProduct,
                  arguments: code,
                );
            },
            child: Padding(
              padding: EdgeInsets.all(8.sdpSpace),
              child: SvgPicture.asset(
                AppAssets.barcode,
                width: 20.sdpIcon,
                height: 20.sdpIcon,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsGrid() {
    final stats = MockCatalog.stats;
    return Column(
      children: [
        Row(
          children: [
            _statCell(AppStrings.individualSale, stats.formattedIndividualSale),
            SizedBox(width: 8.sdpSpace),
            _statCell(
              AppStrings.productsSold,
              stats.individualProductsSold.toString(),
            ),
            SizedBox(width: 8.sdpSpace),
            _statCell(
              AppStrings.incentiveLabel,
              stats.formattedIndividualIncentive,
              isPrimary: true,
            ),
          ],
        ),
        SizedBox(height: 8.sdpSpace),
        Row(
          children: [
            _statCell(AppStrings.branchSale, stats.formattedBranchSale),
            SizedBox(width: 8.sdpSpace),
            _statCell(
              AppStrings.productsSold,
              stats.branchProductsSold.toString(),
            ),
            SizedBox(width: 8.sdpSpace),
            _statCell(
              AppStrings.incentiveLabel,
              stats.formattedBranchIncentive,
              isPrimary: true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _statCell(String label, String value, {bool isPrimary = false}) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12.sdpSpace),
        decoration: BoxDecoration(
          color: AppColors.statCell,
          borderRadius: BorderRadius.circular(12.sdpRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PText.extraSmall(label, fontColor: AppColors.caption),
            SizedBox(height: 4.sdpSpace),
            PText.title(
              value,
              fontWeight: FontWeight.w700,
              fontColor: isPrimary ? AppColors.primary : AppColors.textDark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _saleCard(SaleEntry entry) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60.sdpSize,
                height: 80.sdpSize,
                decoration: BoxDecoration(
                  color: AppColors.statCell,
                  borderRadius: BorderRadius.circular(8.sdpRadius),
                ),
                child: const Icon(Icons.local_bar, color: AppColors.primary),
              ),
              SizedBox(width: 12.sdpSpace),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PText.subTitle(
                      entry.productName,
                      fontWeight: FontWeight.w600,
                    ),
                    SizedBox(height: 4.sdpSpace),
                    Row(
                      children: [
                        PText.medium(
                          AppStrings.categoryLabel,
                          fontColor: AppColors.textGrey,
                        ),
                        PText.medium(
                          entry.category,
                          fontColor: AppColors.primary,
                        ),
                      ],
                    ),
                    SizedBox(height: 2.sdpSpace),
                    Row(
                      children: [
                        PText.medium(
                          AppStrings.brandLabel,
                          fontColor: AppColors.textGrey,
                        ),
                        PText.medium(entry.brand, fontColor: AppColors.primary),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.sdpSpace),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.sdpSpace,
                  vertical: 4.sdpSpace,
                ),
                decoration: BoxDecoration(
                  color: AppColors.qtyBadgeBg,
                  borderRadius: BorderRadius.circular(20.sdpRadius),
                ),
                child: PText.extraSmall(
                  'x${entry.quantity}',
                  fontColor: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.sdpSpace),
            child: const Divider(height: 1, color: AppColors.borderLight),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PText.extraSmall(
                      AppStrings.typeLabel,
                      fontColor: AppColors.caption,
                    ),
                    SizedBox(height: 2.sdpSpace),
                    PText.subTitle(
                      entry.typeLabel,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PText.extraSmall(
                      AppStrings.saleAmountLabel,
                      fontColor: AppColors.caption,
                    ),
                    SizedBox(height: 2.sdpSpace),
                    PText.subTitle(
                      entry.formattedSaleAmount,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PText.extraSmall(
                      AppStrings.incentiveLabel,
                      fontColor: AppColors.caption,
                    ),
                    SizedBox(height: 2.sdpSpace),
                    PText.subTitle(
                      entry.formattedIncentive,
                      fontWeight: FontWeight.w600,
                      fontColor: AppColors.primary,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PText.extraSmall(
                    entry.formattedDate,
                    fontColor: AppColors.textGrey,
                  ),
                  SizedBox(height: 2.sdpSpace),
                  PText.extraSmall(
                    entry.formattedTime,
                    fontColor: AppColors.textGrey,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
