import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/managers/date_time_manager.dart';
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

  /// Carries newly submitted [SaleEntry] items so [_SalesTabState] can prepend
  /// them instantly without waiting for the next API refresh.
  static final ValueNotifier<List<SaleEntry>> pendingSaleNotifier =
      ValueNotifier(const []);

  @override
  State<SalesTab> createState() => _SalesTabState();
}

class _SalesTabState extends State<SalesTab> {
  late final ScrollController _scrollController;
  static const _monthNames = [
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
  static final _apiDateFormat = DateFormat('yyyy-MM-dd');

  final List<SaleEntry> _entries = [];
  SalesStats _stats = SalesStats.empty;
  bool _loading = true;
  bool _loadingMore = false;
  // Guards background refreshes when the tab is re-activated. _requestSeq is
  // monotonically increasing so a stale response from a cancelled fetch is
  // dropped (mirrors the _sessionGeneration guard in the dashboard cubits).
  bool _refreshing = false;
  int _requestSeq = 0;
  bool _hasMore = true;
  int _currentPage = 1;
  static const int _pageSize = 20;
  // Batch size used when the "All" period is selected: records are pulled in
  // page-limit-based chunks of 100 until a short batch signals completion.
  static const int _allBatchSize = 100;
  String _selectedPeriod = 'Today';
  final _periodFieldKey = GlobalKey();

  /// "All" fetches every record without date filtering, in progressive batches.
  bool get _isAllPeriod => _selectedPeriod == 'All';

  List<String> get _periodOptions {
    final now = DateTimeManager.instance.nowIst;
    String m(int idx) => _monthNames[(idx % 12 + 12) % 12];
    return [
      'Today',
      'This Week',
      m(now.month - 1),
      m(now.month - 2),
      m(now.month - 3),
      'All',
    ];
  }

  /// Maps the selected period to the `date_from` / `date_to` range expected by
  /// `GET /sales/my`. Sales are stored with an IST `saleDate` (yyyy-MM-dd).
  ({String from, String to}) _periodRange(String period) {
    final now = DateTimeManager.instance.nowIst;
    String fmt(DateTime d) => _apiDateFormat.format(d);

    if (period == 'Today') {
      final today = fmt(now);
      return (from: today, to: today);
    }

    if (period == 'This Week') {
      final startOfWeek = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: now.weekday - 1));
      return (from: fmt(startOfWeek), to: fmt(now));
    }

    // A month option (e.g. "Sep") covers that whole calendar month.
    final monthIndex = _monthNames.indexOf(period);
    if (monthIndex != -1) {
      // Walk back from the current month to resolve the year of the label.
      var year = now.year;
      var offset = now.month - 1 - monthIndex;
      while (offset < 0) {
        offset += 12;
        year -= 1;
      }
      final firstDay = DateTime(year, monthIndex + 1, 1);
      final lastDay = DateTime(year, monthIndex + 2, 0);
      return (from: fmt(firstDay), to: fmt(lastDay));
    }

    final today = fmt(now);
    return (from: today, to: today);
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
    _scrollController.addListener(_onScroll);
    _updateEntries();
    // Refresh data when the Sales tab becomes active again (IndexedStack keeps tabs alive).
    DashboardScreen.tabNotifier.addListener(_onTabChanged);
    SalesTab.pendingSaleNotifier.addListener(_onPendingSale);
  }

  void _onScroll() {
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    final threshold = 300.0;
    if (currentScroll >= maxScroll - threshold) {
      _loadMore();
    }
  }

  void _onTabChanged() {
    if (mounted && !_loading && DashboardScreen.tabNotifier.value == 1) {
      // Returning to the Sales tab re-fetches page 1 in the background: the
      // existing list and stat cards stay visible (no skeleton) and swap in
      // only once fresh data arrives. Failures leave the current content intact.
      _refreshSilently();
    }
  }

  /// Prepends entries that were just submitted and folds their amounts into
  /// the stat cards, then clears the notifier.
  void _onPendingSale() {
    final newEntries = SalesTab.pendingSaleNotifier.value;
    if (newEntries.isEmpty || !mounted) return;
    SalesTab.pendingSaleNotifier.value = const []; // consume
    setState(() {
      _entries.insertAll(0, newEntries);
      // "All" covers every date, so the new sale always counts. Other periods
      // that don't cover today (e.g. a past month) keep their totals untouched.
      if (_isAllPeriod) {
        _stats = _statsWithAddedSales(_stats, newEntries);
      } else {
        final range = _periodRange(_selectedPeriod);
        final today = _apiDateFormat.format(DateTimeManager.instance.nowIst);
        if (today.compareTo(range.from) >= 0 &&
            today.compareTo(range.to) <= 0) {
          _stats = _statsWithAddedSales(_stats, newEntries);
        }
      }
    });
  }

  /// Adds the just-submitted [entries] on top of [stats], bucketing totals by
  /// sale type so the stat cards reflect the new sale instantly.
  SalesStats _statsWithAddedSales(SalesStats stats, List<SaleEntry> entries) {
    var updated = stats;
    for (final entry in entries) {
      if (entry.type == SaleEntryType.branch) {
        updated = updated.copyWith(
          branchSale: updated.branchSale + entry.saleAmount,
          branchProductsSold: updated.branchProductsSold + entry.quantity,
          branchIncentive: updated.branchIncentive + entry.incentive,
        );
      } else {
        updated = updated.copyWith(
          individualSale: updated.individualSale + entry.saleAmount,
          individualProductsSold:
              updated.individualProductsSold + entry.quantity,
          individualIncentive: updated.individualIncentive + entry.incentive,
        );
      }
    }
    return updated;
  }

  /// Full (re)load that shows the [_SalesSkeleton]: used for the initial
  /// fetch and when the user explicitly switches period. Clears the visible
  /// list so the fresh dataset replaces whatever is on screen.
  Future<void> _updateEntries() async {
    setState(() {
      _entries.clear();
      _stats = SalesStats.empty;
      _currentPage = 1;
      _hasMore = true;
      _loading = true;
      _refreshing = false;
      // Cancel any in-flight fetch (e.g. a multi-batch "All" run) so its
      // response is dropped by the seq guard instead of leaking into the
      // newly selected period, and free _loadMore to start the fresh load.
      ++_requestSeq;
      _loadingMore = false;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _refreshing || !_hasMore) return;
    final seq = ++_requestSeq;
    setState(() => _loadingMore = true);
    try {
      if (_isAllPeriod) {
        await _loadAllBatches(seq);
        return;
      }
      final range = _periodRange(_selectedPeriod);
      final result = await resolveSalesRepository().getMySales(
        page: _currentPage,
        limit: _pageSize,
        dateFrom: range.from,
        dateTo: range.to,
      );
      if (!mounted || seq != _requestSeq) return;
      final sales = result.entries;
      setState(() {
        _entries.addAll(sales);
        _stats = result.stats;
        _currentPage++;
        _hasMore = sales.length == _pageSize;
        _loadingMore = false;
        if (_loading) _loading = false;
      });
    } catch (_) {
      if (!mounted || seq != _requestSeq) return;
      setState(() {
        _loadingMore = false;
        if (_loading) _loading = false;
      });
    }
  }

  /// Progressive "All" loader: sends no `date_from` / `date_to`, requests
  /// batches of [_allBatchSize] records, appends and renders each batch as it
  /// arrives, and automatically continues to the next page until a short batch
  /// signals that every record has been processed.
  Future<void> _loadAllBatches(int seq) async {
    var page = _currentPage;
    var hasMore = true;
    while (hasMore) {
      final result = await resolveSalesRepository().getMySales(
        page: page,
        limit: _allBatchSize,
      );
      if (!mounted || seq != _requestSeq) return;
      hasMore = result.entries.length == _allBatchSize;
      page++;
      setState(() {
        _entries.addAll(result.entries);
        _stats = result.stats;
        _currentPage = page;
        _hasMore = hasMore;
        if (_loading) _loading = false;
      });
    }
    if (!mounted || seq != _requestSeq) return;
    setState(() => _loadingMore = false);
  }

  /// Silent background refresh triggered when the Sales tab is re-activated.
  /// Unlike [_updateEntries] it neither clears the visible list/stats nor sets
  /// [_loading], so the [_SalesSkeleton] never appears — page 1 is re-fetched
  /// and atomically replaces the content only on success. On failure the
  /// existing data is left untouched, keeping the experience non-disruptive.
  Future<void> _refreshSilently() async {
    if (_loading || _loadingMore || _refreshing) return;
    final seq = ++_requestSeq;
    setState(() => _refreshing = true);
    try {
      final fresh = <SaleEntry>[];
      var stats = SalesStats.empty;
      var nextPage = 2;
      var hasMore = false;
      if (_isAllPeriod) {
        // "All": no date params; walk every 100-record batch into a local
        // list so the visible content is replaced atomically at the end.
        var page = 1;
        var more = true;
        while (more) {
          final result = await resolveSalesRepository().getMySales(
            page: page,
            limit: _allBatchSize,
          );
          fresh.addAll(result.entries);
          stats = result.stats;
          more = result.entries.length == _allBatchSize;
          page++;
        }
        nextPage = page;
        hasMore = false; // the loop drained every available record
      } else {
        final range = _periodRange(_selectedPeriod);
        final result = await resolveSalesRepository().getMySales(
          page: 1,
          limit: _pageSize,
          dateFrom: range.from,
          dateTo: range.to,
        );
        fresh.addAll(result.entries);
        stats = result.stats;
        nextPage = 2;
        hasMore = result.entries.length == _pageSize;
      }
      if (!mounted || seq != _requestSeq) return;
      setState(() {
        _entries
          ..clear()
          ..addAll(fresh);
        _stats = stats;
        _currentPage = nextPage;
        _hasMore = hasMore;
        _refreshing = false;
      });
    } catch (_) {
      // Stay silent: keep the currently visible data on any failure.
      if (mounted && seq == _requestSeq) setState(() => _refreshing = false);
    }
  }

  @override
  void dispose() {
    DashboardScreen.tabNotifier.removeListener(_onTabChanged);
    SalesTab.pendingSaleNotifier.removeListener(_onPendingSale);
    _scrollController.removeListener(_onScroll);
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
            minHeight: 40.sdpSize + 48.sdpSize + 12.sdpSpace,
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: PText.title(
                        _selectedPeriod == 'Today'
                            ? AppStrings.todaysSale
                            : '$_selectedPeriod Sales',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    _periodDropdown(),
                  ],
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

  /// The Today / This Week period selector. Rendered inline at the right end
  /// of the section title row (mirrors the tasks page `_filterRow` layout),
  /// so its GlobalKey anchors the FloatingDropdown to that position.
  Widget _periodDropdown() {
    return GestureDetector(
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
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        const PText.heading3(AppStrings.sales, fontWeight: FontWeight.w700),
        const Spacer(),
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
    return Column(
      children: [
        Row(
          children: [
            _statCell(
              AppStrings.individualSale,
              _stats.formattedIndividualSale,
            ),
            SizedBox(width: 8.sdpSpace),
            _statCell(
              AppStrings.productsSold,
              '${_stats.individualProductsSold}',
            ),
            SizedBox(width: 8.sdpSpace),
            _statCell(
              AppStrings.incentiveLabel,
              _stats.formattedIndividualIncentive,
              isPrimary: true,
            ),
          ],
        ),
        SizedBox(height: 8.sdpSpace),
        Row(
          children: [
            _statCell(AppStrings.branchSale, _stats.formattedBranchSale),
            SizedBox(width: 8.sdpSpace),
            _statCell(AppStrings.productsSold, '${_stats.branchProductsSold}'),
            SizedBox(width: 8.sdpSpace),
            _statCell(
              AppStrings.incentiveLabel,
              _stats.formattedBranchIncentive,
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
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.searchProduct),
      child: Container(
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
                        'Incentive Type',
                        fontColor: AppColors.caption,
                      ),
                      SizedBox(height: 2.sdpSpace),
                      PText.subTitle(
                        entry.incentiveType ?? '--',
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
      ),
    );
  }
}

/// Page-load skeleton — shown while the sales API is being called.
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
