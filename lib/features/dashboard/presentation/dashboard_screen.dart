import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:geocoding/geocoding.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/cache/cache_helper.dart';
import '../../../core/cache/pref_keys.dart';
import '../../../core/config/app_config.dart';
import '../../../core/managers/date_time_manager.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/attendance_store.dart';

import '../../../core/utils/p_text.dart';
import '../../../core/utils/toast_helper.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/exit_app_dialog.dart';
import '../../../core/widgets/notification_bell.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/sticky_header_delegate.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../core/services/live_location_service.dart';
import '../../../core/services/push_notification_service.dart';
import '../../attendance/presentation/attendance_dialogs.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../bloc/dashboard_cubit.dart';
import '../../profile/bloc/announcements_cubit.dart';
import '../../profile/bloc/events_cubit.dart';
import '../../profile/bloc/notifications_cubit.dart';
import '../../profile/presentation/profile_fragment.dart';
import '../../sales/presentation/sales_tab.dart';
import '../../tasks/presentation/tasks_tab.dart';

class DashboardScreen extends StatefulWidget {
  // ponytail: global notifier to allow nested sales flow to return to Sales tab after submit
  static final ValueNotifier<int> tabNotifier = ValueNotifier<int>(0);

  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentTab = 0;

  @override
  void initState() {
    super.initState();
    debugPrint(
      '[Dashboard] accessToken: ${CacheHelper.getString(PrefKeys.authToken)}',
    );
    DashboardScreen.tabNotifier.value = 0;
    _currentTab = 0;
    DashboardScreen.tabNotifier.addListener(_onTabNotifier);
    // Live-location tracking spans the whole authenticated session — the
    // dashboard is the session root, so it starts here and stops on dispose.
    unawaited(LiveLocationService.instance.start());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProfileBloc>().add(LoadProfile());
      context.read<DashboardCubit>().load();
      context.read<EventsCubit>().loadEvents();
      context.read<AnnouncementsCubit>().loadAnnouncements();
      context.read<NotificationsCubit>().loadNotifications();

      final payload = PushNotificationService.checkAndClearPendingNavigation();
      if (payload != null) {
        PushNotificationService.handleNotificationPayload(payload);
      }
    });
  }

  void _onTabNotifier() {
    if (DashboardScreen.tabNotifier.value != _currentTab && mounted) {
      if (DashboardScreen.tabNotifier.value == 0) {
        // Returning to Home re-fetches every dashboard API in the
        // background: no loading indicator or skeleton is shown, the
        // existing content stays visible and swaps in once fresh data
        // arrives (failures are swallowed — stale data beats a blank card).
        context.read<DashboardCubit>().refreshSilently();
        context.read<EventsCubit>().refreshSilently();
        context.read<AnnouncementsCubit>().refreshSilently();
        context.read<NotificationsCubit>().refreshSilently();
      }
      setState(() => _currentTab = DashboardScreen.tabNotifier.value);
    }
  }

  @override
  void dispose() {
    DashboardScreen.tabNotifier.removeListener(_onTabNotifier);
    unawaited(LiveLocationService.instance.stop());
    super.dispose();
  }

  String get _todayDate {
    final now = DateTimeManager.instance.nowIst;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  Future<void> _onBackPressed() async {
    // ponytail: exit gate is always the home tab — other tabs go home first.
    if (DashboardScreen.tabNotifier.value != 0) {
      DashboardScreen.tabNotifier.value = 0;
      return;
    }
    final exit = await showExitAppDialog(context);
    if (exit && context.mounted) SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBackPressed();
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffold,
        body: SafeArea(
          top: false,
          bottom: Platform.isIOS ? false : true,
          child: IndexedStack(
            index: _currentTab,
            children: [
              _homeFragment(context),
              const SalesTab(),
              const TasksTab(),
              const ProfileFragment(),
            ],
          ),
        ),
        bottomNavigationBar: BottomNav(
          currentIndex: _currentTab,
          onTap: (i) => DashboardScreen.tabNotifier.value = i,
        ),
      ),
    );
  }

  Widget _homeHeaderRow() {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        final initials = profile?.initials ?? 'US';
        final name = profile?.name ?? 'User';
        final imageUrl = profile?.photoUrl;

        return Container(
          color: AppColors.scaffold,
          alignment: Alignment.center,
          padding: EdgeInsets.fromLTRB(
            16.sdpSpace,
            60.sdpSize,
            16.sdpSpace,
            10.sdpSpace,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.profileView),
                child: Container(
                  width: 40.sdpSize,
                  height: 40.sdpSize,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: state.photoBytes != null
                      ? Image.memory(state.photoBytes!, fit: BoxFit.cover)
                      : imageUrl != null && imageUrl.trim().isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: AppConfig.fullUrl(imageUrl.trim()),
                          fit: BoxFit.cover,
                          placeholder: (_, __) => _initialsAvatar(initials),
                          errorWidget: (_, __, ___) =>
                              _initialsAvatar(initials),
                        )
                      : _initialsAvatar(initials),
                ),
              ),
              SizedBox(width: 12.sdpSpace),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PText(
                      'Welcome back,',
                      level: AppFontLevel.small,
                      fontColor: AppColors.textGrey,
                    ),
                    PText(
                      name,
                      level: AppFontLevel.title,
                      fontWeight: FontWeight.w700,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Center(
                child: GestureDetector(
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.notifications),
                  child: const NotificationBell(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _initialsAvatar(String initials) {
    return Center(
      child: PText(
        initials,
        level: AppFontLevel.subTitle,
        fontWeight: FontWeight.w600,
        fontColor: Colors.white,
      ),
    );
  }

  Widget _homeFragment(BuildContext context) {
    final dashboard = context.watch<DashboardCubit>().state.dashboard;
    final checkInStr = dashboard?.checkInTime;
    final checkOutStr = dashboard?.checkOutTime;
    final hasApiCheckIn =
        checkInStr != null && checkInStr.isNotEmpty && checkInStr != '--';
    final hasApiCheckOut =
        checkOutStr != null && checkOutStr.isNotEmpty && checkOutStr != '--';

    final isCheckedIn =
        AttendanceStore.isCheckedIn ||
        (hasApiCheckIn && !hasApiCheckOut && !AttendanceStore.isCheckedOut);
    final isCheckedOut = AttendanceStore.isCheckedOut || hasApiCheckOut;

    final checkInTime =
        AttendanceStore.checkInTime ?? (hasApiCheckIn ? checkInStr : '--');
    final checkOutTime =
        AttendanceStore.checkOutTime ?? (hasApiCheckOut ? checkOutStr : '--');
    final apiHoursWorked = dashboard?.hoursWorked;
    final hasApiHoursWorked =
        apiHoursWorked != null &&
        apiHoursWorked.isNotEmpty &&
        apiHoursWorked != '--';

    final hoursWorked = hasApiHoursWorked
        ? apiHoursWorked
        : ((isCheckedIn || isCheckedOut) ? '00h 00m' : '--');
    final totalTasks = dashboard?.totalTasks ?? 0;
    final overdueTasks = dashboard?.overdueTasks ?? 0;
    final dueTodayTasks = dashboard?.dueTodayTasks ?? 0;
    final incentiveAmount = dashboard?.incentiveAmount ?? 0;
    final leaderboard = dashboard?.leaderboard;

    return CustomScrollView(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: StickyHeaderDelegate(
            height: MediaQuery.of(context).size.height * 0.12,
            minHeight: 60.sdpSize + 56.sdpSize + 10.sdpSpace,
            child: _homeHeaderRow(),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.all(16.sdpSpace),
          sliver: SliverList.list(
            children: [
              Container(
                padding: EdgeInsets.all(16.sdpSpace),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.sdpRadius),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          AppAssets.clock,
                          width: 16.sdpIcon,
                          height: 16.sdpIcon,
                        ),
                        SizedBox(width: 6.sdpSpace),
                        const PText(
                          AppStrings.todayAttendance,
                          level: AppFontLevel.title,
                          fontWeight: FontWeight.w600,
                        ),
                        const Spacer(),
                        PText(
                          _todayDate,
                          level: AppFontLevel.small,
                          fontColor: AppColors.textGrey,
                        ),
                      ],
                    ),
                    SizedBox(height: 16.sdpSpace),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const PText(
                                'CHECKED IN',
                                level: AppFontLevel.small,
                                fontWeight: FontWeight.w500,
                                fontColor: Color(0xFF8A8A8A),
                              ),
                              SizedBox(height: 4.sdpSpace),
                              PText(
                                checkInTime,
                                level: AppFontLevel.title,
                                fontWeight: FontWeight.w700,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 36.sdpSize,
                          color: AppColors.borderLight,
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(left: 16.sdpSpace),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const PText(
                                  'HOURS WORKED',
                                  level: AppFontLevel.small,
                                  fontWeight: FontWeight.w500,
                                  fontColor: Color(0xFF8A8A8A),
                                ),
                                SizedBox(height: 4.sdpSpace),
                                PText(
                                  hoursWorked,
                                  level: AppFontLevel.title,
                                  fontWeight: FontWeight.w700,
                                  fontColor: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.sdpSpace),
                    if (isCheckedOut)
                      SizedBox(
                        width: double.infinity,
                        height: 48.sdpSize,
                        child: OutlinedButton(
                          onPressed: null,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24.sdpRadius),
                            ),
                          ),
                          child: PText(
                            'Checked Out ($checkOutTime)',
                            level: AppFontLevel.title,
                            fontWeight: FontWeight.w700,
                            fontColor: AppColors.textGrey,
                          ),
                        ),
                      )
                    else if (isCheckedIn)
                      SizedBox(
                        width: double.infinity,
                        height: 48.sdpSize,
                        child: OutlinedButton(
                          onPressed: () async {
                            final selfieResult = await Navigator.pushNamed(
                              context,
                              AppRoutes.selfieCapture,
                            );
                            if (selfieResult == null ||
                                selfieResult is! String ||
                                selfieResult.isEmpty)
                              return;
                            if (!context.mounted) return;

                            // Fetch incomplete tasks assigned directly or to
                            // the employee's branch — when tasks are pending
                            // the user must justify the checkout first.
                            bool hasPending = false;
                            int totalPending = 0;
                            int dueTodayCount = 0;
                            int overdueCount = 0;
                            List<dynamic> pendingTasksList = [];

                            try {
                              final taskRes = await resolveTaskRepository()
                                  .getCheckoutPendingTasks();
                              final data =
                                  taskRes['data'] as Map<String, dynamic>?;
                              if (data != null) {
                                hasPending = data['hasPendingTasks'] == true;
                                totalPending =
                                    (data['totalPending'] as num?)?.toInt() ??
                                    0;
                                dueTodayCount =
                                    (data['dueTodayCount'] as num?)?.toInt() ??
                                    0;
                                overdueCount =
                                    (data['overdueCount'] as num?)?.toInt() ??
                                    0;
                                pendingTasksList =
                                    (data['tasks'] as List<dynamic>?) ?? [];
                              }
                            } catch (_) {}

                            if (!context.mounted) return;

                            String? checkOutReason;

                            if (hasPending && totalPending > 0) {
                              final enteredReason =
                                  await TaskNotCompletedDialog.show(
                                    context,
                                    totalPending: totalPending,
                                    dueTodayCount: dueTodayCount,
                                    overdueCount: overdueCount,
                                    tasks: pendingTasksList,
                                  );
                              if (enteredReason == null ||
                                  enteredReason.trim().isEmpty ||
                                  !context.mounted) {
                                return;
                              }
                              checkOutReason = enteredReason.trim();
                            } else {
                              final confirmed =
                                  await CheckoutConfirmDialog.show(context);
                              if (confirmed != true || !context.mounted) return;
                            }

                            if (!mounted) return;

                            // Capture fresh coordinates for the checkout
                            // payload — the store may be empty after a restart.
                            final pos = await GpsVerificationDialog.show(
                              context,
                            );
                            if (pos == null || !context.mounted) return;
                            AttendanceStore.setCoordinates(
                              pos.latitude,
                              pos.longitude,
                            );
                            final placemark = await _resolvePlacemark(
                              pos.latitude,
                              pos.longitude,
                            );

                            String? selfieUrl;
                            try {
                              ToastHelper.show(context, 'Uploading selfie...');
                              selfieUrl = await resolveAttendanceRepository()
                                  .uploadSelfie(selfieResult);
                              if (selfieUrl == null)
                                throw Exception('No URL returned');
                            } catch (e) {
                              if (context.mounted) {
                                ToastHelper.show(
                                  context,
                                  mapError(e),
                                  isError: true,
                                );
                              }
                              return;
                            }

                            if (!mounted) return;
                            final t =
                                DateTimeManager.instance.currentIstTimeString;

                            try {
                              await resolveAttendanceRepository().checkOut(
                                selfieUrl: selfieUrl,
                                reason: checkOutReason,
                                latitude: pos.latitude,
                                longitude: pos.longitude,
                                city:
                                    placemark?.locality ??
                                    placemark?.subAdministrativeArea,
                                country: placemark?.country,
                                pincode: placemark?.postalCode,
                              );
                              AttendanceStore.setCheckedOut(t);
                            } catch (e) {
                              if (mounted) {
                                ToastHelper.show(
                                  context,
                                  mapError(e),
                                  isError: true,
                                );
                              }
                              return;
                            }

                            if (!mounted) return;
                            await CheckedOutDialog.show(context, time: t);
                            if (mounted) {
                              context.read<DashboardCubit>().load();
                              setState(() {});
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24.sdpRadius),
                            ),
                          ),
                          child: const PText(
                            AppStrings.checkOut,
                            level: AppFontLevel.title,
                            fontWeight: FontWeight.w700,
                            fontColor: AppColors.primary,
                          ),
                        ),
                      )
                    else
                      PrimaryButton(
                        label: AppStrings.checkIn,
                        onPressed: () async {
                          final selfieResult = await Navigator.pushNamed(
                            context,
                            AppRoutes.selfieCapture,
                          );
                          if (selfieResult == null ||
                              selfieResult is! String ||
                              selfieResult.isEmpty)
                            return;
                          if (!context.mounted) return;
                          final pos = await GpsVerificationDialog.show(context);
                          if (pos == null || !context.mounted) return;
                          AttendanceStore.setCoordinates(
                            pos.latitude,
                            pos.longitude,
                          );

                          // Upload selfie first
                          String? selfieUrl;
                          try {
                            ToastHelper.show(context, 'Uploading selfie...');
                            selfieUrl = await resolveAttendanceRepository()
                                .uploadSelfie(selfieResult);
                            if (selfieUrl == null)
                              throw Exception('No URL returned');
                          } catch (e) {
                            if (context.mounted) {
                              ToastHelper.show(
                                context,
                                mapError(e),
                                isError: true,
                              );
                            }
                            return; // Do NOT call checkIn API if upload fails
                          }

                          if (!context.mounted) return;
                          final timeStr =
                              DateTimeManager.instance.currentIstTimeString;
                          try {
                            await resolveAttendanceRepository().checkIn(
                              selfieUrl: selfieUrl,
                              latitude: pos.latitude,
                              longitude: pos.longitude,
                            );
                            AttendanceStore.setCheckedIn(timeStr);
                          } catch (e) {
                            if (context.mounted) {
                              ToastHelper.show(
                                context,
                                mapError(e),
                                isError: true,
                              );
                            }
                            return;
                          }
                          if (!context.mounted) return;
                          await AttendanceRecordedDialog.show(
                            context,
                            checkInTime: timeStr,
                          );
                          if (context.mounted) {
                            context.read<DashboardCubit>().load();
                            setState(() {});
                          }
                        },
                      ),
                  ],
                ),
              ),
              SizedBox(height: 16.sdpSpace),
              // Dynamic Events Card
              BlocBuilder<EventsCubit, EventsState>(
                builder: (context, state) {
                  final displayEvents = state.todayEvents.isNotEmpty
                      ? state.todayEvents
                      : (state.upcomingEvents.isNotEmpty
                            ? state.upcomingEvents
                            : state.events);
                  final limitedEvents = displayEvents.take(3).toList();

                  return Container(
                    padding: EdgeInsets.all(16.sdpSpace),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.sdpRadius),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const PText(
                              AppStrings.todayEvents,
                              level: AppFontLevel.title,
                              fontWeight: FontWeight.w700,
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.eventsScreen,
                              ),
                              child: const PText(
                                'View All',
                                level: AppFontLevel.small,
                                fontWeight: FontWeight.w600,
                                fontColor: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.sdpSpace),
                        if (limitedEvents.isEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.sdpSpace),
                            child: const PText.small(
                              'No events scheduled for today.',
                              fontColor: AppColors.textGrey,
                            ),
                          )
                        else
                          for (int i = 0; i < limitedEvents.length; i++) ...[
                            if (i > 0)
                              Divider(
                                color: AppColors.borderLight,
                                height: 16.sdpSpace,
                              ),
                            _eventRow(
                              limitedEvents[i].iconAsset,
                              limitedEvents[i].title,
                            ),
                          ],
                      ],
                    ),
                  );
                },
              ),
              SizedBox(height: 16.sdpSpace),
              // Dynamic Announcements Card
              BlocBuilder<AnnouncementsCubit, AnnouncementsState>(
                builder: (context, state) {
                  final announcements = state.announcements;

                  return Container(
                    padding: EdgeInsets.all(16.sdpSpace),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.sdpRadius),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SvgPicture.asset(
                              AppAssets.chat,
                              width: 16.sdpIcon,
                              height: 16.sdpIcon,
                            ),
                            SizedBox(width: 6.sdpSpace),
                            const PText(
                              AppStrings.latestAnnouncements,
                              level: AppFontLevel.subTitle,
                              fontWeight: FontWeight.w600,
                              fontColor: AppColors.textGrey,
                            ),
                          ],
                        ),
                        SizedBox(height: 12.sdpSpace),
                        if (announcements.isEmpty)
                          const PText(
                            'No announcements available at this moment.',
                            level: AppFontLevel.subTitle,
                          )
                        else
                          ...announcements.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final ann = entry.value;
                            final text = ann.description.isNotEmpty
                                ? '${ann.title} - ${ann.description}'
                                : ann.title;
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: idx == announcements.length - 1
                                    ? 0
                                    : 8.sdpSpace,
                              ),
                              child: PText(text, level: AppFontLevel.subTitle),
                            );
                          }),
                      ],
                    ),
                  );
                },
              ),
              SizedBox(height: 12.sdpSpace),
              // Keep both cards equal-height when task-status chips wrap.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(16.sdpSpace),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.sdpRadius),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PText(
                              'Total $totalTasks tasks',
                              level: AppFontLevel.small,
                              fontColor: AppColors.textGrey,
                            ),
                            SizedBox(height: 8.sdpSpace),
                            Wrap(
                              spacing: 6.sdpSpace,
                              runSpacing: 6.sdpSpace,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6.sdpSpace,
                                    vertical: 4.sdpSpace,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFEBEE),
                                    borderRadius: BorderRadius.circular(
                                      6.sdpRadius,
                                    ),
                                  ),
                                  child: PText(
                                    '$overdueTasks Overdue',
                                    level: AppFontLevel.small,
                                    fontWeight: FontWeight.w600,
                                    fontColor: const Color(0xFFC62828),
                                    maxLines: 1,
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6.sdpSpace,
                                    vertical: 4.sdpSpace,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5E9),
                                    borderRadius: BorderRadius.circular(
                                      6.sdpRadius,
                                    ),
                                  ),
                                  child: PText(
                                    '$dueTodayTasks Due today',
                                    level: AppFontLevel.small,
                                    fontWeight: FontWeight.w600,
                                    fontColor: const Color(0xFF2E7D32),
                                    maxLines: 1,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.sdpSpace),
                            SizedBox(
                              height: 36.sdpSize,
                              child: ElevatedButton(
                                onPressed: () =>
                                    DashboardScreen.tabNotifier.value = 2,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      20.sdpRadius,
                                    ),
                                  ),
                                ),
                                child: const PText(
                                  'View Task →',
                                  level: AppFontLevel.small,
                                  fontWeight: FontWeight.w600,
                                  fontColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 12.sdpSpace),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(16.sdpSpace),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.sdpRadius),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const PText(
                              "Today's Incentive",
                              level: AppFontLevel.small,
                              fontColor: AppColors.textGrey,
                            ),
                            SizedBox(height: 8.sdpSpace),
                            PText(
                              '₹$incentiveAmount.00',
                              level: AppFontLevel.heading2,
                              fontWeight: FontWeight.w800,
                            ),
                            SizedBox(height: 12.sdpSpace),
                            SizedBox(
                              height: 36.sdpSize,
                              child: ElevatedButton(
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.searchProduct,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      20.sdpRadius,
                                    ),
                                  ),
                                ),
                                child: const PText(
                                  'Add Sale →',
                                  level: AppFontLevel.small,
                                  fontWeight: FontWeight.w600,
                                  fontColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.sdpSpace),
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.leaderboard),
                child: Container(
                  padding: EdgeInsets.all(16.sdpSpace),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.sdpRadius),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const PText(
                            AppStrings.performanceLeaderboard,
                            level: AppFontLevel.title,
                            fontWeight: FontWeight.w700,
                          ),
                          const Spacer(),
                          const PText(
                            'View More',
                            level: AppFontLevel.small,
                            fontWeight: FontWeight.w600,
                            fontColor: AppColors.textGrey,
                          ),
                        ],
                      ),
                      SizedBox(height: 12.sdpSpace),
                      Row(
                        children: [
                          SvgPicture.asset(
                            AppAssets.trophy,
                            width: 25.sdpIcon,
                            height: 25.sdpIcon,
                          ),
                          SizedBox(width: 8.sdpSpace),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                PText(
                                  leaderboard?.employeeName ?? 'Your Position',
                                  level: AppFontLevel.subTitle,
                                  fontWeight: FontWeight.w600,
                                ),
                                PText(
                                  leaderboard != null
                                      ? 'Total ${leaderboard.totalUnitsSold} units sold'
                                      : 'Not ranked yet',
                                  level: AppFontLevel.small,
                                  fontColor: AppColors.textGrey,
                                ),
                              ],
                            ),
                          ),
                          PText(
                            leaderboard != null && leaderboard.position > 0
                                ? '#${leaderboard.position}'
                                : '--',
                            level: AppFontLevel.heading2,
                            fontWeight: FontWeight.w800,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.sdpSpace),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds one event row for the dashboard card using the same icon
  /// treatment as the events listing page (events_screen.dart): the event's
  /// type icon (cake/star/calendar) at 28px, with icon and title vertically
  /// centered on one line.
  Widget _eventRow(String icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(icon, width: 28.sdpIcon, height: 28.sdpIcon),
        SizedBox(width: 12.sdpSpace),
        Expanded(child: PText.subTitle(text)),
      ],
    );
  }

  /// Reverse-geocodes [latitude]/[longitude] into a placemark for the
  /// checkout payload; null when the platform geocoder is unavailable.
  Future<Placemark?> _resolvePlacemark(
    double latitude,
    double longitude,
  ) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      return placemarks.isEmpty ? null : placemarks.first;
    } catch (_) {
      return null;
    }
  }
}
