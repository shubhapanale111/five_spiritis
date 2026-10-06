import 'dart:io';

import 'package:dashed_border/dashed_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/image_picker_sheet.dart';
import '../../../core/widgets/no_data_widget.dart';
import '../widgets/product_card_header.dart';
import '../../../core/widgets/primary_button.dart';
import '../bloc/sale_cart_bloc.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../../../data/repositories/sales_repository.dart';
import '../models/sale_models.dart';
import 'sales_dialogs.dart';
import 'sales_tab.dart';
import '../../dashboard/presentation/dashboard_screen.dart';

class ProductSalesEntryScreen extends StatefulWidget {
  const ProductSalesEntryScreen({super.key});

  @override
  State<ProductSalesEntryScreen> createState() =>
      _ProductSalesEntryScreenState();
}

class _ProductSalesEntryScreenState extends State<ProductSalesEntryScreen> {
  final _remarkController = TextEditingController();
  File? _pickedImage;
  bool _submitting = false;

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
    if (cart.isEmpty || _submitting) return;

    final confirmed = await SalesConfirmDialog.show(context, cart);
    if (confirmed != true || !mounted) return;

    setState(() => _submitting = true);
    Map<String, dynamic>? saleResponse;
    try {
      String? uploadedImageUrl;
      if (_pickedImage != null) {
        try {
          uploadedImageUrl = await resolveAttendanceRepository().uploadSelfie(_pickedImage!.path);
        } catch (_) {}
      }

      saleResponse = await resolveSalesRepository().createSale(
        items: cart.items,
        remark: _remarkController.text.trim(),
        proofImageUrl: uploadedImageUrl,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mapError(e))),
        );
      }
      return;
    }

    if (!mounted) return;

    // Build SaleEntry objects from the API response and push them to SalesTab
    // so the list updates instantly without a separate API call.
    try {
      if (saleResponse != null) {
        final responseData = _parseSaleEntries(
          saleResponse,
          cart.items,
        );
        if (responseData.isNotEmpty) {
          SalesTab.pendingSaleNotifier.value = responseData;
        }
      }
    } catch (_) {}

    context.read<SaleCartBloc>().add(ClearCart());
    setState(() => _submitting = false);
    await SalesSubmittedDialog.show(context);
    if (!mounted) return;
    // Land back on the Sales tab: pop this screen and every screen below it
    // (search/scan) down to the dashboard, then switch it to the Sales tab.
    DashboardScreen.tabNotifier.value = 1;
    Navigator.of(context).popUntil(
      ModalRoute.withName(AppRoutes.dashboard),
    );
  }

  /// Converts the `createSale` API response into [SaleEntry] objects.
  /// Falls back to building entries from the cart items when the response
  /// doesn't include full product detail.
  List<SaleEntry> _parseSaleEntries(
    Map<String, dynamic> response,
    List<CartItem> cartItems,
  ) {
    final now = DateTime.now();
    // Try to extract items from the API response.
    final data = response['data'];
    final rawItems = (data is Map ? data['items'] : null) as List?;

    if (rawItems != null && rawItems.isNotEmpty) {
      return rawItems.whereType<Map>().expand((si) {
        final siMap = Map<String, dynamic>.from(si);
        final qty = (siMap['quantity'] as num?)?.toInt() ?? 1;
        return List.generate(1, (_) => SaleEntry(
          productName: siMap['productName']?.toString() ?? 'Product',
          category: siMap['categoryName']?.toString() ?? '',
          brand: siMap['brandName']?.toString() ?? '',
          imageUrl: siMap['productImageUrl']?.toString(),
          type: SaleEntryType.individual,
          saleAmount: (siMap['total'] as num?)?.toInt() ??
              (siMap['price'] as num?)?.toInt() ?? 0,
          incentive: (siMap['totalIncentive'] as num?)?.toInt() ?? (siMap['incentiveAmount'] as num?)?.toInt() ?? 0,
          dateTime: now,
          quantity: qty,
          incentiveType: siMap['incentiveType']?.toString(),
        ));
      }).toList();
    }

    // Fallback: build from the local cart items.
    return cartItems.map((item) => SaleEntry(
      productName: item.product.name,
      category: item.product.category,
      brand: item.product.brand,
      imageUrl: item.product.imageUrl,
      type: SaleEntryType.individual,
      saleAmount: item.total,
      incentive: item.product.incentiveAmount * item.qty,
      dateTime: now,
      quantity: item.qty,
    )).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(title: AppStrings.cart),
      body: BlocBuilder<SaleCartBloc, CartState>(
        builder: (_, state) {
          // ponytail: empty cart = bare NoDataWidget, nothing else on screen.
          if (state.isEmpty) {
            return const Center(
              child: NoDataWidget(
                title: AppStrings.emptyCart,
                subtitle: AppStrings.emptyCartSubtitle,
                icon: Icons.shopping_cart_outlined,
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16.sdpSpace),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PText.title(
                        AppStrings.addedProducts,
                        fontWeight: FontWeight.w700,
                      ),
                      SizedBox(height: 12.sdpSpace),
                      Column(
                        children: state.items
                            .map(
                              (item) => Padding(
                                padding: EdgeInsets.only(bottom: 12.sdpSpace),
                                child: _cartItemCard(item),
                              ),
                            )
                            .toList(),
                      ),
                      SizedBox(height: 20.sdpSpace),

                      const PText.title(
                        AppStrings.uploadImage,
                        fontWeight: FontWeight.w700,
                      ),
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
                                  borderRadius: BorderRadius.circular(
                                    8.sdpRadius,
                                  ),
                                  child: Image.file(
                                    _pickedImage!,
                                    height: 120.sdpSize,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Column(
                                  children: [
                                    SvgPicture.asset(
                                      AppAssets.uploadCamera,
                                      width: 32.sdpIcon,
                                      height: 32.sdpIcon,
                                    ),
                                    SizedBox(height: 8.sdpSpace),
                                    const PText.subTitle(
                                      AppStrings.uploadImage,
                                      fontWeight: FontWeight.w600,
                                    ),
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

                      const PText.extraSmall(
                        AppStrings.remarkOptional,
                        fontColor: AppColors.caption,
                      ),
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
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.sdpRadius),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.sdpRadius),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 100.sdpSpace),
                    ],
                  ),
                ),
              ),
              // Sticky bottom summary (outer state — no nested builder)
              Container(
                padding: EdgeInsets.fromLTRB(
                  16.sdpSpace,
                  12.sdpSpace,
                  16.sdpSpace,
                  16.sdpSpace,
                ),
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
                              const PText.subTitle(
                                AppStrings.totalSalesEntry,
                                fontWeight: FontWeight.w600,
                              ),
                              PText.extraSmall(
                                '${state.totalItems} ${AppStrings.items}',
                                fontColor: AppColors.caption,
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const PText.extraSmall(
                                AppStrings.sellingPrice,
                                fontColor: AppColors.caption,
                              ),
                              PText.heading3(
                                state.formattedSellingPrice,
                                fontWeight: FontWeight.w700,
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 12.sdpSpace),
                      PrimaryButton(
                        label: AppStrings.submitEntry,
                        enabled: state.isNotEmpty,
                        loading: _submitting,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _cartItemCard(CartItem item) {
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
            imageUrl: item.product.imageUrl,
            title: item.product.size != null && item.product.size!.trim().isNotEmpty
                ? '${item.product.name} • ${item.product.size!.trim()}'
                : item.product.name,
            category: item.product.category,
            brand: item.product.brand,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.sdpSpace),
            child: const Divider(height: 1, color: AppColors.borderLight),
          ),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PText.extraSmall(
                    AppStrings.sellingPrice,
                    fontColor: AppColors.caption,
                  ),
                  if (item.product.hasDiscount) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        PText.title(
                          item.product.formattedSaleAmount,
                          fontWeight: FontWeight.w700,
                        ),
                        SizedBox(width: 6.sdpSpace),
                        Text(
                          item.product.formattedMrpAmount,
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
                      item.product.formattedSaleAmount,
                      fontWeight: FontWeight.w700,
                    ),
                ],
              ),
              SizedBox(width: 12.sdpSpace),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.qtyBadgeBg,
                    borderRadius: BorderRadius.circular(24.sdpRadius),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.sdpSpace,
                    vertical: 4.sdpSpace,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _qtyButton(
                        icon: '−',
                        onTap: item.qty <= 1
                            ? null
                            : () => context.read<SaleCartBloc>().add(
                                DecrementQty(item.product.id),
                              ),
                      ),
                      PText.title(
                        '${item.qty}'.padLeft(2, '0'),
                        fontWeight: FontWeight.w700,
                      ),
                      _qtyButton(
                        icon: '+',
                        onTap: item.qty >= 20
                            ? null
                            : () => context.read<SaleCartBloc>().add(
                                IncrementQty(item.product.id),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 12.sdpSpace),
              GestureDetector(
                onTap: () => context.read<SaleCartBloc>().add(
                  RemoveFromCart(item.product.id),
                ),
                child: SvgPicture.asset(
                  AppAssets.trash,
                  width: 30.sdpIcon,
                  height: 30.sdpIcon,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qtyButton({required String icon, required VoidCallback? onTap}) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 44.sdpSize,
        height: 44.sdpSize,
        alignment: Alignment.center,
        child: PText.title(
          icon,
          fontWeight: FontWeight.w700,
          fontColor: enabled ? AppColors.textDark : AppColors.textDisabled,
        ),
      ),
    );
  }
}
