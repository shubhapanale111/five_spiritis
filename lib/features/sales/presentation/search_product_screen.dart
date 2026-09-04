import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/no_data_widget.dart';
import '../bloc/sale_cart_bloc.dart';
import '../models/mock_catalog.dart';
import '../models/sale_models.dart';
import '../widgets/product_card_header.dart';
import '../widgets/sales_search_bar.dart';

class SearchProductScreen extends StatefulWidget {
  final String? initialQuery;
  const SearchProductScreen({super.key, this.initialQuery});

  @override
  State<SearchProductScreen> createState() => _SearchProductScreenState();
}

class _SearchProductScreenState extends State<SearchProductScreen> {
  final _controller = TextEditingController();
  late String _query;

  List<SaleProduct> get _results => MockCatalog.instance.search(_query);

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery ?? '';
    if (_query.isNotEmpty) _controller.text = _query;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
    );
  }

  Future<void> _scanBarcode() async {
    final code = await Navigator.pushNamed(context, AppRoutes.scanBarcode) as String?;
    if (code != null && code.isNotEmpty && mounted) {
      setState(() {
        _controller.text = code;
        _query = code;
      });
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
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16.sdpSpace),
              child: SalesSearchBar(
                controller: _controller,
                onChanged: (v) => setState(() => _query = v),
                onScan: _scanBarcode,
                autofocus: true,
              ),
            ),
            Expanded(child: _productList()),
          ],
        ),
      ),
    );
  }

  Widget _productList() {
    if (_results.isEmpty) {
      return const NoDataWidget(
        title: AppStrings.noProductsAdded,
        subtitle: 'Try searching for a different product',
        icon: Icons.search_off_outlined,
      );
    }
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
      itemCount: _results.length,
      itemBuilder: (_, i) => _productCard(_results[i]),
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
            title: '${product.name} • 750ml',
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
                  PText.extraSmall(AppStrings.sellingPrice, fontColor: AppColors.caption),
                  PText.title(product.formattedPrice, fontWeight: FontWeight.w700),
                ],
              ),
              SizedBox(width: 12.sdpSpace),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PText.extraSmall(AppStrings.incentiveLabel, fontColor: AppColors.caption),
                  PText.title(
                    '₹${(product.price * 0.04).round()}',
                    fontWeight: FontWeight.w700,
                    fontColor: AppColors.primary,
                  ),
                ],
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => context.read<SaleCartBloc>().add(AddToCart(product)),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.sdpSpace, vertical: 10.sdpSpace),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(24.sdpRadius),
                  ),
                  child: const PText.title(
                    AppStrings.addProduct,
                    fontColor: Colors.white,
                    fontWeight: FontWeight.w700,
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
