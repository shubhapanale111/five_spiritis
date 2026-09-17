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
import '../bloc/announcements_cubit.dart';

class _Notif {
  final String id;
  final String icon;
  final String title;
  final String body;
  final String time;
  bool unread;
  _Notif({
    required this.id,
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
  final Set<String> _readIds = {};
  final Set<String> _deletedIds = {};

  final _defaultItems = [
    _Notif(
      id: 'mock-1',
      icon: AppAssets.notifProduct,
      title: 'New Product Added',
      body: 'Premium Espresso Blend has been added.',
      time: '15 min ago',
      unread: true,
    ),
    _Notif(
      id: 'mock-2',
      icon: AppAssets.notifFinance,
      title: 'Incentive Amount Change',
      body: 'Espresso Blend Incentive change from 40 Rs to 45 Rs.',
      time: '1h ago',
      unread: true,
    ),
    _Notif(
      id: 'mock-3',
      icon: AppAssets.notifTask,
      title: 'New Task Assigned',
      body: 'Warehouse wine stock calculation-due by 21st Aug 5 PM',
      time: '2h ago',
      unread: true,
    ),
    _Notif(
      id: 'mock-4',
      icon: AppAssets.notifAdvSalary,
      title: 'Salary Advance Status',
      body: 'Your salary advance request SAR-2024-0847 has been approved.',
      time: 'Yesterday',
      unread: false,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncBadge());
  }

  List<_Notif> _buildItems(AnnouncementsState state) {
    final list = <_Notif>[];
    for (final a in state.announcements) {
      if (_deletedIds.contains(a.id)) continue;
      final isUnread = !_readIds.contains(a.id);
      list.add(
        _Notif(
          id: a.id,
          icon: a.iconAsset,
          title: a.title,
          body: a.description,
          time: a.timeAgo,
          unread: isUnread,
        ),
      );
    }
    for (final d in _defaultItems) {
      if (_deletedIds.contains(d.id)) continue;
      final isUnread = _readIds.contains(d.id) ? false : d.unread;
      list.add(
        _Notif(
          id: d.id,
          icon: d.icon,
          title: d.title,
          body: d.body,
          time: d.time,
          unread: isUnread,
        ),
      );
    }
    return list;
  }

  void _syncBadge() {
    if (!mounted) return;
    final annState = context.read<AnnouncementsCubit>().state;
    final items = _buildItems(annState);
    final count = items.where((n) => n.unread).length;
    context.read<NotificationBadgeCubit>().setCount(count);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: const CommonAppBar(
        title: AppStrings.notifications,
        subtitle: AppStrings.updatesAlerts,
      ),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: BlocConsumer<AnnouncementsCubit, AnnouncementsState>(
          listener: (context, state) => _syncBadge(),
          builder: (context, state) {
            final allItems = _buildItems(state);
            final visible = _unreadOnly
                ? allItems.where((n) => n.unread).toList()
                : allItems;
            final unreadCount = allItems.where((n) => n.unread).length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16.sdpSpace),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
                  child: Row(
                    children: [
                      _tab(
                        AppStrings.all,
                        !_unreadOnly,
                        null,
                        () => setState(() => _unreadOnly = false),
                      ),
                      SizedBox(width: 20.sdpSpace),
                      _tab(
                        AppStrings.unread,
                        _unreadOnly,
                        unreadCount,
                        () => setState(() => _unreadOnly = true),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.sdpSpace),
                Expanded(
                  child: visible.isEmpty
                      ? RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: () =>
                              context.read<AnnouncementsCubit>().refresh(),
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: 100.sdpSpace),
                              const NoDataWidget(
                                title: 'No notifications',
                                subtitle: 'You are all caught up',
                                icon: Icons.notifications_outlined,
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: () =>
                              context.read<AnnouncementsCubit>().refresh(),
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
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
                ),
              ],
            );
          },
        ),
      ),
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
                        setState(() {
                          if (n.unread) {
                            _readIds.add(n.id);
                          } else {
                            _readIds.remove(n.id);
                          }
                        });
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
                        setState(() => _deletedIds.add(n.id));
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
