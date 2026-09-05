import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';

class AppBadge extends StatelessWidget {
  const AppBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 6.sdpSpace,
        vertical: 2.sdpSpace,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(10.sdpRadius),
      ),
      child: PText.extraSmall(
        count >= 100 ? '99+' : '$count',
        fontColor: Colors.white,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}