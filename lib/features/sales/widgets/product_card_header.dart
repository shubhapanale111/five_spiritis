import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';

/// Square product thumb — white, fine border, image contained.
/// ponytail: one thumb everywhere; icon fallback keeps dead URLs invisible.
class ProductThumb extends StatelessWidget {
  final String? imageUrl;
  final double size;

  const ProductThumb({super.key, this.imageUrl, this.size = 100});

  @override
  Widget build(BuildContext context) {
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
        child: imageUrl == null
            ? _fallback()
            : CachedNetworkImage(
                imageUrl: imageUrl!,
                //imageUrl: "",
                fit: BoxFit.cover,
                placeholder: (_, __) => _fallback(),
                errorWidget: (_, __, ___) => _fallback(),
              ),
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

/// Shared top row: square thumb + bold title + Category/Brand lines.
/// [trailing] sits right of the title (e.g. the x2 qty pill on sales).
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
                children: [
                  PText.medium(
                    AppStrings.categoryLabel,
                    fontColor: AppColors.textGrey,
                  ),
                  PText.medium(
                    category,
                    fontWeight: FontWeight.w600,
                    fontColor: AppColors.primary,
                  ),
                ],
              ),
              SizedBox(height: 2.sdpSpace),
              Row(
                children: [
                  PText.medium(
                    AppStrings.brandLabel,
                    fontColor: AppColors.textGrey,
                  ),
                  PText.medium(
                    brand,
                    fontWeight: FontWeight.w600,
                    fontColor: AppColors.primary,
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

/// Small static pill (x2 qty badge on sales cards).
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
