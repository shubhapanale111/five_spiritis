import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/session/local_session_manager.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/notification_bell.dart';
import '../../../data/repositories/auth_repository.dart';
import '../bloc/profile_bloc.dart';
import '../widgets/profile_top_card.dart';

class ProfileFragment extends StatelessWidget {
  const ProfileFragment({super.key});

  static const _menuItems = [
    (
      icon: AppAssets.profileMyProfile,
      label: AppStrings.myProfile,
      route: AppRoutes.profileView,
    ),
    (
      icon: AppAssets.profileLeaderboard,
      label: AppStrings.leaderboard,
      route: AppRoutes.leaderboard,
    ),
    (
      icon: AppAssets.profileEvent,
      label: AppStrings.event,
      route: AppRoutes.eventsScreen,
    ),
    (
      icon: AppAssets.profileAttendance,
      label: AppStrings.attendance,
      route: AppRoutes.attendanceListing,
    ),
    (
      icon: AppAssets.profileSalaryDetails,
      label: AppStrings.salaryDetails,
      route: AppRoutes.salaryDetails,
    ),
    (
      icon: AppAssets.profileWelfare,
      label: AppStrings.welfare,
      route: AppRoutes.welfare,
    ),
    (
      icon: AppAssets.profileNotification,
      label: AppStrings.notifications,
      route: AppRoutes.notifications,
    ),
    (
      icon: AppAssets.profileChangePin,
      label: AppStrings.changeSecurityPin,
      route: AppRoutes.changePin,
    ),
    (
      icon: AppAssets.barcode,
      label: 'NFC Management',
      route: AppRoutes.nfcManagement,
    ),
  ];

  Future<void> _onLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: EdgeInsets.symmetric(horizontal: 24.sdpSpace),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.sdpRadius),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24.sdpSpace,
            28.sdpSpace,
            24.sdpSpace,
            24.sdpSpace,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PText.heading3(
                AppStrings.logoutConfirmation,
                fontWeight: FontWeight.w800,
                fontColor: AppColors.textDark,
              ),
              SizedBox(height: 12.sdpSpace),
              PText.small(
                AppStrings.logoutConfirmationMsg,
                fontWeight: FontWeight.w500,
                fontColor: AppColors.primary,
              ),
              SizedBox(height: 28.sdpSpace),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: Size(0, 44.sdpSize),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.symmetric(
                        horizontal: 32.sdpSpace,
                        vertical: 12.sdpSpace,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.sdpRadius),
                      ),
                    ),
                    child: PText.title(
                      AppStrings.confirm,
                      fontWeight: FontWeight.w600,
                      fontColor: Colors.white,
                    ),
                  ),
                  SizedBox(width: 20.sdpSpace),
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textDark,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.sdpSpace,
                        vertical: 12.sdpSpace,
                      ),
                    ),
                    child: PText.title(
                      AppStrings.cancel,
                      fontWeight: FontWeight.w600,
                      fontColor: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;

    // Server-side logout is best-effort only — it must never block the
    // redirect back to the login screen when the network is slow or down.
    unawaited(_serverLogout());

    try {
      await LocalSessionManager.clear(context);
    } catch (_) {
      // Never let a session-clear failure block the logout redirect.
    }

    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.welcome,
      (route) => false,
    );
  }

  Future<void> _serverLogout() async {
    try {
      await resolveAuthRepository().logout();
    } catch (_) {
      // Ignore — the local session is already cleared and the user is
      // being redirected to the login screen.
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state.loading && state.profile == null) {
          return const Scaffold(
            backgroundColor: AppColors.scaffold,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        if (state.profile == null) {
          return Scaffold(
            backgroundColor: AppColors.scaffold,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PText.title(
                    state.error ?? 'Unable to load profile',
                    align: TextAlign.center,
                    fontColor: AppColors.textGrey,
                  ),
                  SizedBox(height: 12.sdpSpace),
                  FilledButton(
                    onPressed: () =>
                        context.read<ProfileBloc>().add(LoadProfile()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        final p = state.profile!;
        return Scaffold(
          backgroundColor: AppColors.scaffold,
          body: SafeArea(
            top: true,
            bottom: Platform.isIOS ? false : true,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Container(
                    color: AppColors.scaffold,
                    padding: EdgeInsets.fromLTRB(
                      16.sdpSpace,
                      12.sdpSpace,
                      16.sdpSpace,
                      8.sdpSpace,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: PText.heading3(
                                AppStrings.myAccount,
                                fontWeight: FontWeight.w700,
                                maxLines: 1,
                              ),
                            ),
                            Center(
                              child: InkWell(
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.notifications,
                                ),
                                customBorder: const CircleBorder(),
                                child: const NotificationBell(),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.sdpSpace),
                        ProfileTopCard(
                          profile: p,
                          photoBytes: state.photoBytes,
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    16.sdpSpace,
                    4.sdpSpace,
                    16.sdpSpace,
                    16.sdpSpace,
                  ),
                  sliver: SliverList.list(
                    children: [
                      for (final item in _menuItems) ...[
                        _menuTile(context, item.icon, item.label, item.route),
                        SizedBox(height: 10.sdpSpace),
                      ],
                      SizedBox(height: 6.sdpSpace),
                      _logoutTile(context),
                      SizedBox(height: 16.sdpSpace),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _menuTile(
    BuildContext context,
    String icon,
    String label,
    String route,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.sdpRadius),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(14.sdpRadius),
        child: Container(
          padding: EdgeInsets.all(14.sdpSpace),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.sdpRadius),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Row(
            children: [
              SvgPicture.asset(icon, width: 25.sdpIcon, height: 25.sdpIcon),
              SizedBox(width: 12.sdpSpace),
              Expanded(
                child: PText.subTitle(label, fontWeight: FontWeight.w600),
              ),
              SvgPicture.asset(
                AppAssets.rightChevron,
                width: 25.sdpIcon,
                height: 25.sdpIcon,
                colorFilter: const ColorFilter.mode(
                  AppColors.textGrey,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _logoutTile(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.sdpRadius),
      child: InkWell(
        onTap: () => _onLogout(context),
        borderRadius: BorderRadius.circular(14.sdpRadius),
        child: Container(
          padding: EdgeInsets.all(14.sdpSpace),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.sdpRadius),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  AppAssets.logout,
                  width: 25.sdpIcon,
                  height: 25.sdpIcon,
                ),
                SizedBox(width: 8.sdpSpace),
                PText.subTitle(
                  AppStrings.logout,
                  fontWeight: FontWeight.w600,
                  fontColor: AppColors.error,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
