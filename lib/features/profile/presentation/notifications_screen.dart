import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/blocs/notification_badge_cubit.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/no_data_widget.dart';

class _Notif {
  final String icon;
  final String title;
  final String body;
  final String time;
  bool unread;
  _Notif({
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
    required this.unread,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _unreadOnly = false;

  final _items = [
    _Notif(
      icon: AppAssets.notifProduct,
      title: 'New Product Added',
      body: 'Premium Espresso Blend has been added.',
      time: '15 min ago',
      unread: true,
    ),
    _Notif(
      icon: AppAssets.notifFinance,
      title: 'Incentive Amount Change',
      body: 'Espresso Blend Incentive change from 40 Rs to 45 Rs.',
      time: '1h ago',
      unread: true,
    ),
    _Notif(
      icon: AppAssets.notifTask,
      title: 'New Task Assigned',
      body: 'Warehouse wine stock calculation-due by 21st Aug 5 PM',
      time: '2h ago',
      unread: true,
    ),
    _Notif(
      icon: AppAssets.notifAdvSalary,
      title: 'Salary Advance Status',
      body: 'Your salary advance request SAR-2024-0847 has been approved.',
      time: 'Yesterday',
      unread: false,
    ),
    _Notif(
      icon: AppAssets.notifAnnouncement,
      title: 'Company Announcement',
      body: 'Annual company picnic scheduled for November 15 at Central Park.',
      time: 'Oct 14',
      unread: false,
    ),
  ];

  List<_Notif> get _visible =>
      _unreadOnly ? _items.where((n) => n.unread).toList() : _items;

  int get _unreadCount => _items.where((n) => n.unread).length;

  @override
  void initState() {
    super.initState();
    _syncBadge();
  }

  void _syncBadge() =>
      context.read<NotificationBadgeCubit>().setCount(_unreadCount);

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: const CommonAppBar(
        title: AppStrings.notifications,
        subtitle: AppStrings.updatesAlerts,
      ),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16.sdpSpace),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
              child: _tabs(),
            ),
            SizedBox(height: 16.sdpSpace),
            Expanded(
              child: visible.isEmpty
                  ? const Center(
                      child: NoDataWidget(
                        title: 'No notifications',
                        subtitle: 'You are all caught up',
                        icon: Icons.notifications_outlined,
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        16.sdpSpace,
                        0,
                        16.sdpSpace,
                        16.sdpSpace,
                      ),
                      itemCount: visible.length,
                      separatorBuilder: (_, __) =>
                          SizedBox(height: 12.sdpSpace),
                      itemBuilder: (_, i) => _card(visible[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabs() {
    return Row(
      children: [
        _tab(AppStrings.all, !_unreadOnly, null,
            () => setState(() => _unreadOnly = false)),
        SizedBox(width: 20.sdpSpace),
        _tab(AppStrings.unread, _unreadOnly, _unreadCount,
            () => setState(() => _unreadOnly = true)),
      ],
    );
  }

  Widget _tab(String label, bool selected, int? count, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PText.title(
                label,
                fontWeight: FontWeight.w700,
                fontColor:
                    selected ? AppColors.textDark : AppColors.textGrey,
              ),
              if (count != null) ...[
                SizedBox(width: 6.sdpSpace),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.sdpSpace,
                    vertical: 2.sdpSpace,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.tanLight,
                    borderRadius: BorderRadius.circular(20.sdpRadius),
                  ),
                  child: PText.small(
                    '$count',
                    fontWeight: FontWeight.w700,
                    fontColor: AppColors.primary,
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 4.sdpSpace),
          Container(
            width: 24.sdpSize,
            height: 3,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(_Notif n) {
    return Container(
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.sdpRadius),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            n.icon,
            width: 56.sdpSize,
            height: 56.sdpSize,
          ),
          SizedBox(width: 12.sdpSpace),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (n.unread) ...[
                      Container(
                        width: 8.sdpSize,
                        height: 8.sdpSize,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 6.sdpSpace),
                    ],
                    Expanded(
                      child: PText.title(
                        n.title,
                        fontWeight: FontWeight.w700,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 8.sdpSpace),
                    PText.small(n.time, fontColor: AppColors.textGrey),
                  ],
                ),
                SizedBox(height: 4.sdpSpace),
                PText.medium(
                  n.body,
                  fontColor: n.unread
                      ? AppColors.textDark
                      : AppColors.textGrey,
                ),
                SizedBox(height: 8.sdpSpace),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() => n.unread = !n.unread);
                        _syncBadge();
                      },
                      child: PText.medium(
                        n.unread
                            ? AppStrings.markAsRead
                            : AppStrings.markAsUnread,
                        fontColor: AppColors.primary,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() => _items.remove(n));
                        _syncBadge();
                      },
                      child: SvgPicture.asset(
                        AppAssets.trash,
                        width: 22.sdpIcon,
                        height: 22.sdpIcon,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
