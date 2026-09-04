import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../utils/p_text.dart';
import '../utils/sdp.dart';

/// Figma CommonAppBar: white 56h (mediaQuery/safe-area aware), arrow-left.svg
/// back, center title. No bottom divider.
class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool? showBack;

  const CommonAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.showBack,
  });

  @override
  Size get preferredSize =>
      Size.fromHeight(subtitle != null ? 72 : kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final bool canPop = showBack ?? Navigator.canPop(context);
    final barHeight = subtitle != null ? 90.0 : kToolbarHeight;
    return Container(
      color: AppColors.scaffold,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: barHeight,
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
                    child: subtitle != null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              PText.heading4(
                                title,
                                fontWeight: FontWeight.w700,
                                fontColor: AppColors.textDark,
                              ),
                              PText.small(
                                subtitle!,
                                fontColor: AppColors.textGrey,
                              ),
                            ],
                          )
                        : PText.heading4(
                            title,
                            fontWeight: FontWeight.w700,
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
      ),
    );
  }
}
