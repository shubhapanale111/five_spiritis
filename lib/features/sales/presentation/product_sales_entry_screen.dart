import 'dart:io';

import 'package:dashed_border/dashed_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/image_picker_sheet.dart';
import '../../../core/widgets/primary_button.dart';
import '../bloc/sale_cart_bloc.dart';
import '../models/mock_catalog.dart';
import '../models/sale_models.dart';
import 'sales_dialogs.dart';

class ProductSalesEntryScreen extends StatefulWidget {
  const ProductSalesEntryScreen({super.key});

  @override
  State<ProductSalesEntryScreen> createState() => _ProductSalesEntryScreenState();
}

class _ProductSalesEntryScreenState extends State<ProductSalesEntryScreen> {
  final _remarkController = TextEditingController();
  File? _pickedImage;

  @override
  void dispose() {
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await ImagePickerSheet.pick(context);
    if (file != null) setState(() => _pickedImage = file);
  }

  Future<void> _submit() async {
    final cart = context.read<SaleCartBloc>().state;
    if (cart.isEmpty) return;

    final confirmed = await showSalesConfirmDialog(context, cart);
    if (confirmed != true || !mounted) return;

    // Simulate submission: append to mock catalog
    for (final item in cart.items) {
      MockCatalog.instance.extraTodaySales.add(SaleEntry(
        productName: item.product.name,
        category: item.product.category,
        brand: item.product.brand,
        type: SaleEntryType.single,
        saleAmount: item.total,
        incentive: (item.total * 0.04).round(),
        dateTime: DateTime.now(),
        quantity: item.qty,
      ));
    }
    context.read<SaleCartBloc>().add(ClearCart());
    if (!mounted) return;
    await showSalesSubmittedDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(title: AppStrings.cart),
      body: Column(
        children: [
        Expanded(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.sdpSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Added Products
              const PText.title(AppStrings.addedProducts, fontWeight: FontWeight.w700),
              SizedBox(height: 12.sdpSpace),
              BlocBuilder<SaleCartBloc, CartState>(
                builder: (_, state) {
                  if (state.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(24.sdpSpace),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.sdpRadius),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const PText.medium(
                        AppStrings.noProductsAdded,
                        fontColor: AppColors.textGrey,
                        align: TextAlign.center,
                      ),
                    );
                  }
                  return Column(
                    children: state.items.map((item) => Padding(
                      padding: EdgeInsets.only(bottom: 12.sdpSpace),
                      child: _cartItemCard(item),
                    )).toList(),
                  );
                },
              ),
              SizedBox(height: 20.sdpSpace),

              // Upload Image
              const PText.title(AppStrings.uploadImage, fontWeight: FontWeight.w700),
              SizedBox(height: 12.sdpSpace),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: DashedBorder(
                      color: AppColors.primary,
                      dashLength: 6,
                      dashGap: 4,
                      borderRadius: BorderRadius.circular(16.sdpRadius),
                    ),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 24.sdpSpace),
                    child: _pickedImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8.sdpRadius),
                            child: Image.file(_pickedImage!, height: 120.sdpSize, fit: BoxFit.cover),
                          )
                        : Column(
                            children: [
                              SvgPicture.asset(
                                AppAssets.uploadCamera,
                                width: 32.sdpIcon,
                                height: 32.sdpIcon,
                              ),
                              SizedBox(height: 8.sdpSpace),
                              const PText.subTitle(AppStrings.uploadImage, fontWeight: FontWeight.w600),
                              SizedBox(height: 4.sdpSpace),
                              const PText.medium(
                                AppStrings.uploadImageHint,
                                fontColor: AppColors.caption,
                                align: TextAlign.center,
                                maxLines: 2,
                              ),
                            ],
                          ),
                  ),
              ),
              SizedBox(height: 20.sdpSpace),

              // Remark
              const PText.extraSmall(AppStrings.remarkOptional, fontColor: AppColors.caption),
              SizedBox(height: 8.sdpSpace),
              TextField(
                controller: _remarkController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: AppStrings.remarkHint,
                  hintStyle: const TextStyle(color: AppColors.caption),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.all(12.sdpSpace),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.sdpRadius),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.sdpRadius),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.sdpRadius),
                    borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                ),
              ),
              SizedBox(height: 100.sdpSpace),
            ],
          ),
        ),
        ),
        // Sticky bottom summary
        BlocBuilder<SaleCartBloc, CartState>(
          builder: (_, state) => Container(
            padding: EdgeInsets.fromLTRB(16.sdpSpace, 12.sdpSpace, 16.sdpSpace, 16.sdpSpace),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.borderLight)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const PText.subTitle(AppStrings.totalSalesEntry, fontWeight: FontWeight.w600),
                          PText.extraSmall('${state.totalItems} ${AppStrings.items}', fontColor: AppColors.caption),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const PText.extraSmall(AppStrings.sellingPrice, fontColor: AppColors.caption),
                          PText.heading3(state.formattedSellingPrice, fontWeight: FontWeight.w700),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 12.sdpSpace),
                  PrimaryButton(
                    label: AppStrings.submitEntry,
                    enabled: state.isNotEmpty,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
        ],
      ),
    );
  }

  Widget _cartItemCard(CartItem item) {
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product info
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
                    PText.subTitle(item.product.name, fontWeight: FontWeight.w600),
                    SizedBox(height: 4.sdpSpace),
                    Row(
                      children: [
                        PText.medium(AppStrings.categoryLabel, fontColor: AppColors.textGrey),
                        PText.medium(item.product.category, fontColor: AppColors.primary),
                      ],
                    ),
                    SizedBox(height: 2.sdpSpace),
                    Row(
                      children: [
                        PText.medium(AppStrings.brandLabel, fontColor: AppColors.textGrey),
                        PText.medium(item.product.brand, fontColor: AppColors.primary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.sdpSpace),
            child: const Divider(height: 1, color: AppColors.borderLight),
          ),
          // Price, quantity stepper, delete
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PText.extraSmall(AppStrings.sellingPrice, fontColor: AppColors.caption),
                  PText.title(item.product.formattedPrice, fontWeight: FontWeight.w700),
                ],
              ),
              const Spacer(),
              // Quantity stepper
              Container(
                decoration: BoxDecoration(
                  color: AppColors.stepperBg,
                  borderRadius: BorderRadius.circular(8.sdpRadius),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _qtyButton(
                      icon: '-',
                      onTap: () => context.read<SaleCartBloc>().add(DecrementQty(item.product.id)),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.sdpSpace),
                      child: PText.subTitle('${item.qty}', fontWeight: FontWeight.w700),
                    ),
                    _qtyButton(
                      icon: '+',
                      onTap: () => context.read<SaleCartBloc>().add(IncrementQty(item.product.id)),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.sdpSpace),
              // Delete
              GestureDetector(
                onTap: () => context.read<SaleCartBloc>().add(RemoveFromCart(item.product.id)),
                child: SvgPicture.asset(
                  AppAssets.trash,
                  width: 20.sdpIcon,
                  height: 20.sdpIcon,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qtyButton({required String icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32.sdpSize,
        height: 32.sdpSize,
        alignment: Alignment.center,
        child: PText.subTitle(icon, fontWeight: FontWeight.w700),
      ),
    );
  }
}
