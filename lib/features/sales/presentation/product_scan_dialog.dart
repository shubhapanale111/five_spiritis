import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';
import '../models/sale_models.dart';
import '../widgets/product_card_header.dart';

/// Shows the scanned product's details and asks the user to confirm adding it
/// to the sales cart.
///
/// Returns `true` when the user taps "Add to Cart"; returns `false`/`null`
/// when the popup is dismissed, in which case nothing is added.
class ProductScanDialog extends StatelessWidget {
  final SaleProduct product;

  const ProductScanDialog({super.key, required this.product});

  static Future<bool?> show(BuildContext context, SaleProduct product) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.sdpRadius),
        ),
        child: ProductScanDialog(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = product.size != null && product.size!.trim().isNotEmpty
        ? '${product.name} • ${product.size!.trim()}'
        : product.name;

    return Padding(
      padding: EdgeInsets.all(24.sdpSpace),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56.sdpSize,
              height: 56.sdpSize,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(Icons.qr_code_scanner, size: 26, color: Colors.white),
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            const PText.heading4(
              AppStrings.productFound,
              fontWeight: FontWeight.w700,
              align: TextAlign.center,
            ),
            SizedBox(height: 16.sdpSpace),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.sdpSpace),
              decoration: BoxDecoration(
                color: AppColors.statCell,
                borderRadius: BorderRadius.circular(12.sdpRadius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductCardHeader(
                    imageUrl: product.imageUrl,
                    title: title,
                    category: product.category,
                    brand: product.brand,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.sdpSpace),
                    child: const Divider(height: 1, color: AppColors.borderLight),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const PText.extraSmall(
                              AppStrings.sellingPrice,
                              fontColor: AppColors.caption,
                            ),
                            if (product.hasDiscount)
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
                              )
                            else
                              PText.title(
                                product.formattedSaleAmount,
                                fontWeight: FontWeight.w700,
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const PText.extraSmall(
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
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.sdpSpace),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: AppStrings.cancel,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                SizedBox(width: 12.sdpSpace),
                Expanded(
                  child: PrimaryButton(
                    label: AppStrings.addToCart,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}