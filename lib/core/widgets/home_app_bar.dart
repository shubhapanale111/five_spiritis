import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../utils/sdp.dart';
import '../utils/p_text.dart';

/// Figma HomeAppBar: white 56h, bell.svg with maroon badge dot, center title, bottom divider.
/// Used on dashboard/attendance screens with BottomNav.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBellBadge;
  final VoidCallback? onBellTap;

  const HomeAppBar({super.key, required this.title, this.showBellBadge = true, this.onBellTap});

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
              SizedBox(width: 24.sdpIcon),
              Expanded(
                child: Center(
                  child: PText.heading4(title, fontWeight: FontWeight.w600, fontColor: AppColors.textDark),
                ),
              ),
              GestureDetector(
                onTap: onBellTap,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SvgPicture.asset(
                      AppAssets.bell,
                      width: 24.sdpIcon,
                      height: 24.sdpIcon,
                    ),
                    if (showBellBadge)
                      Positioned(
                        right: -2.sdpSize,
                        top: -2.sdpSize,
                        child: Container(
                          width: 8.sdpSize,
                          height: 8.sdpSize,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}