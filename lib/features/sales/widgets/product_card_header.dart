import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/config/app_config.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';

/// ponytail: one thumb everywhere; icon fallback keeps dead URLs invisible.
class ProductThumb extends StatelessWidget {
  final String? imageUrl;
  final double size;

  const ProductThumb({super.key, this.imageUrl, this.size = 100});

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      debugPrint('[ProductThumb] imageUrl is NULL or EMPTY -> showing default fallback logo');
      return _buildContainer(_fallback());
    }

    final fullUrl = AppConfig.fullUrl(imageUrl!.trim());
    debugPrint('[ProductThumb] Rendering image | raw="$imageUrl" => fullUrl="$fullUrl"');

    return _buildContainer(
      CachedNetworkImage(
        imageUrl: fullUrl,
        fit: BoxFit.cover,
        placeholder: (_, __) {
          debugPrint('[ProductThumb] Loading image placeholder for "$fullUrl"');
          return _fallback();
        },
        errorWidget: (_, errorUrl, error) {
          debugPrint(
            '[ProductThumb] FAILED to load product image! '
            'url="$errorUrl" | error=$error -> showing default fallback logo',
          );
          return _fallback();
        },
      ),
    );
  }

  Widget _buildContainer(Widget child) {
    return Container(
      width: size.sdpSize,
      height: size.sdpSize,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.sdpRadius),
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
      child: ClipRRect(
        clipBehavior: Clip.hardEdge,
        borderRadius: BorderRadius.circular(10.sdpRadius),
        child: child,
      ),
    );
  }

  Widget _fallback() => Container(
    color: Colors.white,
    alignment: Alignment.center,
    child: SvgPicture.asset(
      AppAssets.themeLogo,
      width: 48.sdpSize,
      height: 48.sdpSize,
    ),
  );
}

class ProductCardHeader extends StatelessWidget {
  final String? imageUrl;
  final String title;
  final String category;
  final String brand;
  final Widget? trailing;

  const ProductCardHeader({
    super.key,
    this.imageUrl,
    required this.title,
    required this.category,
    required this.brand,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProductThumb(imageUrl: imageUrl),
        SizedBox(width: 12.sdpSpace),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: PText.title(title, fontWeight: FontWeight.w700),
                  ),
                  if (trailing != null) ...[
                    SizedBox(width: 8.sdpSpace),
                    trailing!,
                  ],
                ],
              ),
              SizedBox(height: 4.sdpSpace),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PText.medium(
                    AppStrings.categoryLabel,
                    fontColor: AppColors.textGrey,
                  ),
                  Expanded(
                    child: PText.medium(
                      category,
                      fontWeight: FontWeight.w600,
                      fontColor: AppColors.primary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.sdpSpace),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PText.medium(
                    AppStrings.brandLabel,
                    fontColor: AppColors.textGrey,
                  ),
                  Expanded(
                    child: PText.medium(
                      brand,
                      fontWeight: FontWeight.w600,
                      fontColor: AppColors.primary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class QtyPill extends StatelessWidget {
  final String text;

  const QtyPill(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10.sdpSpace,
        vertical: 4.sdpSpace,
      ),
      decoration: BoxDecoration(
        color: AppColors.qtyBadgeBg,
        borderRadius: BorderRadius.circular(20.sdpRadius),
      ),
      child: PText.extraSmall(
        text,
        fontColor: AppColors.textDark,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
