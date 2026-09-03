import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../theme/app_font.dart';
import '../utils/sdp.dart';

/// Figma BottomNav: 5 tabs (home/chart/task/trophy/user), active #C99D7B, 72h.
class BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNav({super.key, required this.currentIndex, required this.onTap});

  static const _items = <({String icon, String label})>[
    (icon: 'home', label: 'Home'),
    (icon: 'chart', label: 'Sales'),
    (icon: 'task', label: 'Tasks'),
    (icon: 'user', label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.sdpSpace),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          AppAssets.icon(_items[i].icon),
                          width: 22.sdpIcon,
                          height: 22.sdpIcon,
                          colorFilter: ColorFilter.mode(
                            i == currentIndex ? AppColors.primary : AppColors.textGrey,
                            BlendMode.srcIn,
                          ),
                        ),
                        SizedBox(height: 3.sdpSpace),
                        Text(
                          _items[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFont.of(
                            AppFontLevel.extraSmall,
                            weight: i == currentIndex ? FontWeight.w600 : FontWeight.w400,
                            color: i == currentIndex ? AppColors.primary : AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
