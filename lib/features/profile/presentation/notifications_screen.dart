import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _notifications = [
    (icon: 'check-circle', title: 'Attendance Recorded', time: 'Today, 09:02 AM', unread: true),
    (icon: 'file-text', title: 'New spirits catalogs are updated', time: 'Today, 08:15 AM', unread: true),
    (icon: 'trophy', title: 'You moved to #4 in the leaderboard', time: 'Yesterday, 06:30 PM', unread: false),
    (icon: 'alert', title: 'Pending task: Prepare quarterly sales report', time: '18 Aug, 10:00 PM', unread: false),
    (icon: 'chat', title: 'New announcement from Admin', time: '17 Aug, 11:20 AM', unread: false),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(title: AppStrings.notifications),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: ListView.separated(
          padding: EdgeInsets.all(16.sdpSpace),
          itemCount: _notifications.length,
          separatorBuilder: (_, __) => SizedBox(height: 12.sdpSpace),
          itemBuilder: (context, i) => _notificationCard(i, _notifications[i]),
        ),
      ),
    );
  }

  Widget _notificationCard(int index, ({String icon, String title, String time, bool unread}) n) {
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44.sdpSize,
            height: 44.sdpSize,
            decoration: const BoxDecoration(color: AppColors.tanLight, shape: BoxShape.circle),
            child: Center(child: SvgPicture.asset(AppAssets.icon(n.icon), width: 20.sdpIcon, height: 20.sdpIcon)),
          ),
          SizedBox(width: 12.sdpSpace),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PText.subTitle(n.title, fontWeight: FontWeight.w600),
                SizedBox(height: 4.sdpSpace),
                PText.small(n.time, fontColor: AppColors.textGrey),
              ],
            ),
          ),
          if (n.unread)
            Container(
              width: 8.sdpSize,
              height: 8.sdpSize,
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }
}
