import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/blocs/notification_badge_cubit.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/utils/sdp.dart';
import 'app_badge.dart';

class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBadgeCubit, int>(
      builder: (context, count) => Stack(
        clipBehavior: Clip.none,
        children: [
          SvgPicture.asset(
            AppAssets.bell,
            width: size.sdpSize,
            height: size.sdpSize,
          ),
          Positioned(
            right: -3.sdpSize,
            top: -3.sdpSize,
            child: AppBadge(count: count),
          ),
        ],
      ),
    );
  }
}