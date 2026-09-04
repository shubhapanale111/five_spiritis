import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../utils/p_text.dart';
import '../utils/sdp.dart';

/// Reusable empty-state widget — centred icon in thin circular bg + title + subtitle.
/// Follows UNION_AI NoDataWidget pattern, adapted to FiveSpirit design.
class NoDataWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget? action;

  const NoDataWidget({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.sdpSpace, vertical: 32.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80.sdpSize,
              height: 80.sdpSize,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(icon, size: 40.sdpIcon, color: AppColors.primary),
              ),
            ),
            SizedBox(height: 20.sdpSpace),
            PText.heading4(title, fontWeight: FontWeight.w700, align: TextAlign.center),
            SizedBox(height: 8.sdpSpace),
            PText.subTitle(
              subtitle,
              fontColor: AppColors.textGrey,
              align: TextAlign.center,
            ),
            if (action != null) ...[
              SizedBox(height: 24.sdpSpace),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
