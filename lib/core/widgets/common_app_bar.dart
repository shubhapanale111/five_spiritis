import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../utils/p_text.dart';
import '../utils/sdp.dart';

/// Figma CommonAppBar: white 56h, arrow-left.svg back, center title, bottom divider.
class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showDivider;
  final bool? showBack;

  const CommonAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showDivider = true,
    this.showBack,
  });

  @override
  Size get preferredSize => Size.fromHeight(56.sdpSize);

  @override
  Widget build(BuildContext context) {
    final bool canPop = showBack ?? Navigator.canPop(context);
    return Container(
      height: 100.sdpSize,
      decoration: BoxDecoration(
        color: Colors.white,
        border: showDivider
            ? const Border(
                bottom: BorderSide(color: AppColors.borderLight, width: 1),
              )
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.sdpSpace),
          child: Row(
            children: [
              if (canPop)
                IconButton(
                  icon: SvgPicture.asset(
                    AppAssets.arrowLeft,
                    width: 35.sdpIcon,
                    height: 35.sdpIcon,
                  ),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                )
              else
                SizedBox(width: 24.sdpIcon),
              Expanded(
                child: Center(
                  child: PText.heading4(
                    title,
                    fontWeight: FontWeight.w600,
                    fontColor: AppColors.textDark,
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
