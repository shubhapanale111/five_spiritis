import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/utils/toast_helper.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/floating_dropdown.dart';
import '../../../core/widgets/notification_bell.dart';
import '../../../core/widgets/no_data_widget.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../../core/widgets/sticky_header_delegate.dart';
import '../bloc/sale_cart_bloc.dart';
import '../../../data/repositories/sales_repository.dart';
import '../models/sale_models.dart';
import '../widgets/product_card_header.dart';
import '../widgets/sales_search_bar.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import 'sales_dialogs.dart';

class SalesTab extends StatefulWidget {
  const SalesTab({super.key});

  @override
  State<SalesTab> createState() => _SalesTabState();
}

class _SalesTabState extends State<SalesTab> {
  late final ScrollController _scrollController;
  List<SaleEntry> _entries = [];
  SalesStats? _stats;
  bool _loading = true;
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
    _scrollController = ScrollController();
    _updateEntries();
    // Refresh data when the Sales tab becomes active again (IndexedStack keeps tabs alive).
    DashboardScreen.tabNotifier.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (mounted && !_loading && DashboardScreen.tabNotifier.value == 1) {
      _updateEntries();
    }
  }

  Future<void> _updateEntries() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        resolveSalesRepository().getMySales(),
        resolveSalesRepository().getStats(),
      ]);
      if (mounted) {
        setState(() {
          _entries = results[0] as List<SaleEntry>;
          _stats = results[1] as SalesStats?;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    DashboardScreen.tabNotifier.removeListener(_onTabChanged);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const _SalesSkeleton();
    }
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
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: NoDataWidget(
                title: 'No sales data',
                subtitle: 'No sales recorded for this period',
                icon: Icons.receipt_long_outlined,
              ),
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
                    right: -3.sdpSize,
                    top: -3.sdpSize,
                    child: AppBadge(count: state.totalItems),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(width: 8.sdpSpace),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
          child: const NotificationBell(),
        ),
      ],
    );
  }

  Widget _searchBar(BuildContext context) {
    return SalesSearchBar(
      onFieldTap: () => Navigator.pushNamed(context, AppRoutes.searchProduct),
      onScan: () async {
        final code =
            await Navigator.pushNamed(context, AppRoutes.scanBarcode)
                as String?;
        if (code != null && code.isNotEmpty && context.mounted) {
          await _handleScannedBarcode(context, code);
        }
      },
    );
  }

  Future<void> _handleScannedBarcode(BuildContext context, String code) async {
    final cleanCode = code.trim();
    if (cleanCode.isEmpty) return;

    // Keep any keyboard closed while the scan-result popup is shown.
    FocusManager.instance.primaryFocus?.unfocus();

    bool dialogShowing = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: Container(
            padding: EdgeInsets.all(24.sdpSpace),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.sdpRadius),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppLoadingIndicator(),
                SizedBox(height: 16.sdpSpace),
                PText.subTitle(
                  'Processing barcode...',
                  fontColor: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((_) => dialogShowing = false);

    SaleProduct? product;
    try {
      product = await resolveProductRepository().getProductByBarcode(cleanCode);
    } catch (_) {}

    if (product == null) {
      try {
        final items = await resolveProductRepository().getProducts(
          search: cleanCode,
          limit: 10,
        );
        if (items.isNotEmpty) {
          product = items.firstWhere(
            (p) => p.id == cleanCode,
            orElse: () => items.first,
          );
        }
      } catch (_) {}
    }

    if (dialogShowing && context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      dialogShowing = false;
    }

    if (!context.mounted) return;

    if (product != null) {
      if (product.outOfStock) {
        ToastHelper.show(
          context,
          '${product.name} is out of stock',
          isError: true,
        );
      } else {
        // Show product details first — only add to cart when the user confirms.
        final confirmed = await ProductScanDialog.show(context, product);
        if (confirmed == true && context.mounted) {
          context.read<SaleCartBloc>().add(AddToCart(product));
          ToastHelper.show(context, 'Added to Sales cart');
        }
      }
    } else {
      ToastHelper.show(
        context,
        'Product not found for barcode: $cleanCode',
        isError: true,
      );
    }
  }

  Widget _statsGrid() {
    final stats =
        _stats ??
        const SalesStats(
          individualSale: 0,
          branchSale: 0,
          individualProductsSold: 0,
          branchProductsSold: 0,
          individualIncentive: 0,
          branchIncentive: 0,
        );
    return Column(
      children: [
        Row(
          children: [
            _statCell(AppStrings.individualSale, stats.formattedIndividualSale),
            SizedBox(width: 8.sdpSpace),
            _statCell(
              AppStrings.productsSold,
              '${stats.individualProductsSold}',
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
            _statCell(AppStrings.productsSold, '${stats.branchProductsSold}'),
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
        border: Border.all(color: AppColors.borderLight),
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
          ProductCardHeader(
            imageUrl: entry.imageUrl,
            title: entry.productName,
            category: entry.category,
            brand: entry.brand,
            trailing: QtyPill('x${entry.quantity}'),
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
                  PText.subTitle(
                    entry.formattedTime,
                    fontWeight: FontWeight.w600,
                    fontColor: AppColors.textDark,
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

/// Page-load skeleton — shown while the sales/stats API is being called.
class _SalesSkeleton extends StatelessWidget {
  const _SalesSkeleton();

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16.sdpSpace,
          40.sdpSize,
          16.sdpSpace,
          16.sdpSpace,
        ),
        children: [
          Row(
            children: [
              const SkeletonBox(width: 130, height: 22, radius: 6),
              const Spacer(),
              SkeletonCircle(size: 40),
              SizedBox(width: 8.sdpSpace),
              SkeletonCircle(size: 40),
              SizedBox(width: 8.sdpSpace),
              SkeletonCircle(size: 40),
            ],
          ),
          SizedBox(height: 16.sdpSpace),
          const SkeletonBox(height: 46, radius: 12),
          SizedBox(height: 16.sdpSpace),
          const SkeletonStatsGrid(),
          SizedBox(height: 20.sdpSpace),
          const SkeletonBox(width: 150, height: 18, radius: 6),
          SizedBox(height: 12.sdpSpace),
          for (var i = 0; i < 4; i++)
            Padding(
              padding: EdgeInsets.only(bottom: 12.sdpSpace),
              child: const SkeletonListCard(),
            ),
        ],
      ),
    );
  }
}
