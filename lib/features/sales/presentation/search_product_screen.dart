import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/utils/toast_helper.dart';
import '../../../core/widgets/app_badge.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/no_data_widget.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../../data/repositories/product_repository.dart';
import '../bloc/sale_cart_bloc.dart';
import '../models/sale_models.dart';
import '../widgets/product_card_header.dart';
import '../widgets/sales_search_bar.dart';
import 'sales_dialogs.dart';

class SearchProductScreen extends StatefulWidget {
  final String? initialQuery;
  const SearchProductScreen({super.key, this.initialQuery});

  @override
  State<SearchProductScreen> createState() => _SearchProductScreenState();
}

class _SearchProductScreenState extends State<SearchProductScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late String _query;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  int _requestGeneration = 0;
  static const _pageSize = 200;
  List<SaleProduct> _products = [];
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery ?? '';
    if (_query.isNotEmpty) _controller.text = _query;
    _fetchProducts(reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients ||
        !_hasMore ||
        _loading ||
        _loadingMore) {
      return;
    }
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll > 0 && currentScroll >= maxScroll - 600) {
      _fetchProducts();
    }
  }

  Future<void> _fetchProducts({bool reset = false}) async {
    if (_loadingMore || (!reset && !_hasMore)) return;
    final generation = ++_requestGeneration;
    final page = reset ? 1 : _page + 1;
    if (mounted) {
      setState(() {
        if (reset) {
          _loading = true;
          _loadingMore = false;
          _hasMore = true;
          _page = 1;
          _products = [];
        } else {
          _loadingMore = true;
        }
      });
    }
    try {
      final items = await resolveProductRepository().getProducts(
        search: _query.isNotEmpty ? _query : null,
        page: page,
        limit: _pageSize,
      );
      if (mounted && generation == _requestGeneration) {
        final existingIds = _products.map((product) => product.id).toSet();
        final uniqueItems = items
            .where((item) => existingIds.add(item.id))
            .toList();
        setState(() {
          _products = reset ? uniqueItems : [..._products, ...uniqueItems];
          _page = page;
          _hasMore = items.length >= _pageSize && uniqueItems.isNotEmpty;
          _loading = false;
          _loadingMore = false;
        });
      }
    } catch (_) {
      if (mounted && generation == _requestGeneration) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  void _onSearchChanged(String v) {
    _query = v;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _fetchProducts(reset: true);
    });
  }

  Widget _cartAction(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.productSalesEntry),
      child: BlocBuilder<SaleCartBloc, CartState>(
        builder: (_, state) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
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
    );
  }

  Future<void> _scanBarcode() async {
    final code =
        await Navigator.pushNamed(context, AppRoutes.scanBarcode) as String?;
    if (code != null && code.isNotEmpty && mounted) {
      await _handleScannedBarcode(code);
    }
  }

  Future<void> _handleScannedBarcode(String code) async {
    final cleanCode = code.trim();
    if (cleanCode.isEmpty) return;

    // Keep the keyboard closed while the scan-result popup is shown.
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
      product =
          await resolveProductRepository().getProductByBarcode(cleanCode);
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

    if (dialogShowing && mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      dialogShowing = false;
    }

    if (!mounted) return;

    if (product != null) {
      if (product.outOfStock) {
        ToastHelper.show(
          context,
          '${product.name} is out of stock',
          isError: true,
        );
      } else {
        // Show product details first — only add to cart when the user confirms.
        final foundProduct = product;
        final confirmed = await ProductScanDialog.show(context, foundProduct);
        if (confirmed == true && mounted) {
          context.read<SaleCartBloc>().add(AddToCart(foundProduct));
          ToastHelper.show(context, 'Added to Sales cart');
          setState(() {
            if (!_products.any((p) => p.id == foundProduct.id)) {
              _products.insert(0, foundProduct);
            }
          });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(
        title: AppStrings.searchProduct,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12.sdpSpace),
            child: _cartAction(context),
          ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: SafeArea(
          top: false,
          bottom: Platform.isIOS ? false : true,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16.sdpSpace),
                child: SalesSearchBar(
                  controller: _controller,
                  onChanged: _onSearchChanged,
                  onScan: _scanBarcode,
                ),
              ),
              Expanded(child: _productList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _productList() {
    if (_loading) {
      return const _ProductsSkeleton();
    }
    if (_products.isEmpty) {
      return const NoDataWidget(
        title: AppStrings.noProductsAdded,
        subtitle: 'Try searching for a different product',
        icon: Icons.search_off_outlined,
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollUpdateNotification) {
          _onScroll();
        }
        return false;
      },
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
        itemCount: _products.length + (_loadingMore ? 1 : 0),
        itemBuilder: (_, i) {
          if (i == _products.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          }
          return _productCard(_products[i]);
        },
      ),
    );
  }

  Widget _productCard(SaleProduct product) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.sdpSpace),
      padding: EdgeInsets.all(12.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductCardHeader(
            imageUrl: product.imageUrl,
            title: product.size != null && product.size!.trim().isNotEmpty
                ? '${product.name} • ${product.size!.trim()}'
                : product.name,
            category: product.category,
            brand: product.brand,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.sdpSpace),
            child: const Divider(height: 1, color: AppColors.borderLight),
          ),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PText.extraSmall(
                    AppStrings.sellingPrice,
                    fontColor: AppColors.caption,
                  ),
                  if (product.hasDiscount) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        PText.title(
                          product.formattedSaleAmount,
                          fontWeight: FontWeight.w700,
                        ),
                        SizedBox(width: 6.sdpSpace),
                        Text(
                          product.formattedMrpAmount,
                          style: TextStyle(
                            fontSize: 12.sdpFont,
                            color: AppColors.caption,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),
                  ] else
                    PText.title(
                      product.formattedSaleAmount,
                      fontWeight: FontWeight.w700,
                    ),
                ],
              ),
              SizedBox(width: 12.sdpSpace),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PText.extraSmall(
                    AppStrings.incentiveLabel,
                    fontColor: AppColors.caption,
                  ),
                  PText.title(
                    '₹${product.incentiveAmount}',
                    fontWeight: FontWeight.w700,
                    fontColor: AppColors.primary,
                  ),
                ],
              ),
              const Spacer(),
              BlocBuilder<SaleCartBloc, CartState>(
                builder: (context, state) {
                  final item = state.itemById(product.id);
                  if (item == null) {
                    if (product.outOfStock) {
                      return _cartButton(
                        label: 'Requested',
                        onTap: null,
                        enabled: false,
                      );
                    }
                    return _cartButton(
                      label: AppStrings.addProduct,
                      onTap: () =>
                          context.read<SaleCartBloc>().add(AddToCart(product)),
                    );
                  }
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Remove product',
                        onPressed: () => context.read<SaleCartBloc>().add(
                          RemoveFromCart(product.id),
                        ),
                        icon: const Icon(Icons.delete_outline),
                        color: AppColors.textGrey,
                      ),
                      _qtyButton(
                        Icons.remove,
                        () => context.read<SaleCartBloc>().add(
                          DecrementQty(product.id),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.sdpSpace),
                        child: PText.title(
                          '${item.qty}',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      _qtyButton(
                        Icons.add,
                        () => context.read<SaleCartBloc>().add(
                          IncrementQty(product.id),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cartButton({
    required String label,
    required VoidCallback? onTap,
    bool enabled = true,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 20.sdpSpace,
          vertical: 10.sdpSpace,
        ),
        decoration: BoxDecoration(
          color: enabled ? AppColors.primary : AppColors.textGrey,
          borderRadius: BorderRadius.circular(24.sdpRadius),
        ),
        child: PText.title(
          label,
          fontColor: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.sdpRadius),
      child: Container(
        width: 32.sdpSize,
        height: 32.sdpSize,
        decoration: BoxDecoration(
          color: AppColors.tanLight,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18.sdpIcon, color: AppColors.primary),
      ),
    );
  }
}

/// Page-load skeleton — shown while the product-search API is being called.
class _ProductsSkeleton extends StatelessWidget {
  const _ProductsSkeleton();

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace, vertical: 8.sdpSpace),
        itemCount: 6,
        separatorBuilder: (_, _) => SizedBox(height: 12.sdpSpace),
        itemBuilder: (_, _) => const SkeletonListCard(),
      ),
    );
  }
}
