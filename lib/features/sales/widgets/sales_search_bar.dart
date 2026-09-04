import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';

/// Shared sales search bar — same visuals everywhere.
/// Display mode ([controller] null): fake field, tap opens search page.
/// Edit mode ([controller] set): real editable field bound to the query.
/// Scanner icon behavior comes from [onScan]; left untouched by this widget.
class SalesSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFieldTap;
  final VoidCallback onScan;
  final bool autofocus;

  const SalesSearchBar({
    super.key,
    this.controller,
    this.onChanged,
    this.onFieldTap,
    required this.onScan,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12.sdpSpace,
        vertical: 10.sdpSpace,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sdpRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: controller == null
                ? GestureDetector(
                    onTap: onFieldTap,
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          AppAssets.search,
                          width: 18.sdpIcon,
                          height: 18.sdpIcon,
                          colorFilter: const ColorFilter.mode(
                            AppColors.primary,
                            BlendMode.srcIn,
                          ),
                        ),
                        SizedBox(width: 8.sdpSpace),
                        const PText.medium(
                          AppStrings.searchProductHint,
                          fontColor: AppColors.caption,
                        ),
                      ],
                    ),
                  )
                : Row(
                    children: [
                      SvgPicture.asset(
                        AppAssets.search,
                        width: 18.sdpIcon,
                        height: 18.sdpIcon,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primary,
                          BlendMode.srcIn,
                        ),
                      ),
                      SizedBox(width: 8.sdpSpace),
                      Expanded(
                        child: TextField(
                          controller: controller,
                          onChanged: onChanged,
                          autofocus: autofocus,
                          // ponytail: w500 matches PText.medium default; zero internal
                          // padding matches the display branch — both modes identical.
                          style: AppFont.of(
                            AppFontLevel.medium,
                            weight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                            hintText: AppStrings.searchProductHint,
                            hintStyle: AppFont.of(
                              AppFontLevel.medium,
                              color: AppColors.caption,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onScan,
            child: Padding(
              padding: EdgeInsets.all(8.sdpSpace),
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
}
