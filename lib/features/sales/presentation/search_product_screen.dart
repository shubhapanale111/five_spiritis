import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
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
      appBar: const CommonAppBar(title: AppStrings.searchProduct),
      body: Column(
        children: [
          Padding(padding: EdgeInsets.all(16.sdpSpace), child: _searchBar()),
          Expanded(child: _productList()),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.sdpSpace, vertical: 10.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sdpRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            AppAssets.search,
            width: 18.sdpIcon,
            height: 18.sdpIcon,
            colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
          ),
          SizedBox(width: 8.sdpSpace),
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: (v) => setState(() => _query = v),
              style: const TextStyle(fontSize: 14),
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: AppStrings.searchProductHint,
                hintStyle: TextStyle(color: AppColors.caption),
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _scanBarcode,
            child: Padding(
              padding: EdgeInsets.all(4.sdpSpace),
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
                      product.name,
                      fontWeight: FontWeight.w600,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.sdpSpace),
                    Row(
                      children: [
                        PText.medium(AppStrings.categoryLabel, fontColor: AppColors.textGrey),
                        PText.medium(product.category, fontColor: AppColors.primary),
                      ],
                    ),
                    SizedBox(height: 2.sdpSpace),
                    Row(
                      children: [
                        PText.medium(AppStrings.brandLabel, fontColor: AppColors.textGrey),
                        PText.medium(product.brand, fontColor: AppColors.primary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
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
                  padding: EdgeInsets.symmetric(horizontal: 12.sdpSpace, vertical: 6.sdpSpace),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(24.sdpRadius),
                  ),
                  child: const PText.subTitle(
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
