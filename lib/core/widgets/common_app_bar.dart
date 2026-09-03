import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../theme/app_font.dart';
import '../utils/sdp.dart';

/// Figma CommonAppBar: white 56h, arrow-left.svg back, center title, bottom divider.
class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const CommonAppBar({super.key, required this.title, this.actions});

  @override
  Size get preferredSize => Size.fromHeight(56.sdpSize);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56.sdpSize,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.borderLight, width: 1)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.sdpSpace),
          child: Row(
            children: [
              if (Navigator.canPop(context))
                IconButton(
                  icon: SvgPicture.asset(
                    AppAssets.arrowLeft,
                    width: 24.sdpIcon,
                    height: 24.sdpIcon,
                    colorFilter: const ColorFilter.mode(AppColors.textDark, BlendMode.srcIn),
                  ),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                )
              else
                SizedBox(width: 24.sdpIcon),
              Expanded(
                child: Center(
                  child: Text(
                    title,
                    style: AppFont.of(AppFontLevel.heading4, weight: FontWeight.w600, color: AppColors.textDark),
                  ),
                ),
              ),
              if (actions != null) ...actions!,
              if (actions == null) SizedBox(width: 24.sdpIcon),
            ],
          ),
        ),
      ),
    );
  }
}
