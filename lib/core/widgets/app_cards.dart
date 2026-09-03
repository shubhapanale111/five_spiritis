import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../utils/sdp.dart';
import '../utils/p_text.dart';

/// Tan circle badge (80x80, icon 32) — location / check-circle / alert / camera.
class IconCircle extends StatelessWidget {
  final String icon;
  final double size;
  final Color? bg;
  final Color? color;

  const IconCircle({
    super.key,
    required this.icon,
    this.size = 80,
    this.bg,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.sdpSize,
      height: size.sdpSize,
      decoration: BoxDecoration(
        color: bg ?? AppColors.tanLight,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: SvgPicture.asset(
          AppAssets.icon(icon),
          width: 32.sdpIcon,
          height: 32.sdpIcon,
        ),
      ),
    );
  }
}

/// White rounded card with optional shadow.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool shadow;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 12,
    this.shadow = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(radius.sdpRadius),
      elevation: shadow ? 0 : 0,
      shadowColor: AppColors.shadow,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius.sdpRadius),
        child: Container(
          padding: padding,
          decoration: shadow
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(radius.sdpRadius),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                )
              : BoxDecoration(
                  borderRadius: BorderRadius.circular(radius.sdpRadius),
                ),
          child: child,
        ),
      ),
    );
  }
}

/// Info row "label / value" used in InfoCard (Employee | Mobile | Device).
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool last;

  const InfoRow({super.key, required this.label, required this.value, this.last = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PText.small(label, fontColor: AppColors.textGrey),
        SizedBox(height: 4.sdpSpace),
        PText.subTitle(value, fontWeight: FontWeight.w500, fontColor: AppColors.textDark),
        if (!last) ...[
          const SizedBox(height: 12),
          Divider(height: 1, thickness: 1, color: AppColors.border),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// InfoCard with Vertical rows = Employee Name | Mobile | Device Id.
class InfoCard extends StatelessWidget {
  final List<({String label, String value})> rows;

  const InfoCard({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rows.length; i++)
            InfoRow(label: rows[i].label, value: rows[i].value, last: i == rows.length - 1),
        ],
      ),
    );
  }
}

/// LocationCard — location icon + City + Country-Pincode.
class LocationCard extends StatelessWidget {
  final String city;
  final String pincode;

  const LocationCard({super.key, required this.city, required this.pincode});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const IconCircle(icon: 'location'),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText.subTitle(city, fontWeight: FontWeight.w600, fontColor: AppColors.textDark),
                const SizedBox(height: 4),
                PText.small(pincode, fontColor: AppColors.textGrey),
              ],
            ),
          ),
        ],
      ),
    );
  }
}