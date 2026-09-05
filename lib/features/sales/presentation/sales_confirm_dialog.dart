import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';
import '../bloc/sale_cart_bloc.dart';

class SalesConfirmDialog extends StatelessWidget {
  final CartState cart;

  const SalesConfirmDialog({super.key, required this.cart});

  static Future<bool?> show(BuildContext context, CartState cart) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.sdpRadius),
        ),
        child: SalesConfirmDialog(cart: cart),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24.sdpSpace),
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
              child: PText.heading2(
                '?',
                fontWeight: FontWeight.w700,
                fontColor: Colors.white,
              ),
            ),
          ),
          SizedBox(height: 16.sdpSpace),
          const PText.heading4(
            AppStrings.areYouSure,
            fontWeight: FontWeight.w700,
            align: TextAlign.center,
          ),
          SizedBox(height: 8.sdpSpace),
          const PText.medium(
            AppStrings.submissionConfirmMsg,
            fontColor: AppColors.textGrey,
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
                const PText.extraSmall(
                  AppStrings.product,
                  fontColor: AppColors.caption,
                ),
                SizedBox(height: 8.sdpSpace),
                for (final item in cart.items)
                  Padding(
                    padding: EdgeInsets.only(bottom: 4.sdpSpace),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: PText.subTitle(
                            '${item.product.name} ${item.product.category}',
                            fontWeight: FontWeight.w600,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.sdpSpace,
                            vertical: 2.sdpSpace,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(6.sdpRadius),
                          ),
                          child: PText.extraSmall(
                            'x${item.qty}',
                            fontColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 12.sdpSpace),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PText.extraSmall(
                    AppStrings.totalItems,
                    fontColor: AppColors.caption,
                  ),
                  PText.heading3(
                    '${cart.totalItems}',
                    fontWeight: FontWeight.w700,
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
                    cart.formattedSellingPrice,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 20.sdpSpace),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: AppStrings.no,
                  onPressed: () => Navigator.pop(context, false),
                ),
              ),
              SizedBox(width: 12.sdpSpace),
              Expanded(
                child: PrimaryButton(
                  label: AppStrings.yes,
                  onPressed: () => Navigator.pop(context, true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}