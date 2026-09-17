import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/attendance_store.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../../../data/repositories/task_repository.dart';
import '../presentation/attendance_dialogs.dart';

class AttendanceListingScreen extends StatefulWidget {
  const AttendanceListingScreen({super.key});

  @override
  State<AttendanceListingScreen> createState() => _AttendanceListingScreenState();
}

class _AttendanceListingScreenState extends State<AttendanceListingScreen> {

  @override
  Widget build(BuildContext context) {
    final records = [
      {
        'date': '18 Aug 2026',
        'in': '09:02 AM',
        'out': '06:05 PM',
        'hours': '08h 03m',
        'leave': false,
      },
      {
        'date': '17 Aug 2026',
        'in': '09:10 AM',
        'out': '06:15 PM',
        'hours': '08h 05m',
        'leave': false,
      },
      {
        'date': '16 Aug 2026',
        'in': '09:10 AM',
        'out': '06:15 PM',
        'hours': '08h 05m',
        'leave': false,
      },
      {'date': '15 Aug 2026', 'in': '', 'out': '', 'hours': '', 'leave': true},
      {
        'date': '14 Aug 2026',
        'in': '09:05 AM',
        'out': '05:58 PM',
        'hours': '07h 53m',
        'leave': false,
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(
        title: AppStrings.attendanceTitle,
        subtitle: AppStrings.attendanceHistory,
        actions: [
          SvgPicture.asset(
            AppAssets.calendar,
            width: 35.sdpIcon,
            height: 35.sdpIcon,
          ),
          SizedBox(width: 12.sdpSpace),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: ListView(
          padding: EdgeInsets.all(16.sdpSpace),
          children: [
            PText.small(
              AppStrings.attendanceHistory,
              fontColor: AppColors.textGrey,
            ),
            SizedBox(height: 12.sdpSpace),
            Container(
              padding: EdgeInsets.all(16.sdpSpace),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.sdpRadius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PText.title(
                        AppStrings.attendanceMonth,
                        fontWeight: FontWeight.w700,
                        fontColor: AppColors.textDark,
                      ),
                      const Spacer(),
                      PText.small(
                        AppStrings.thisMonth,
                        fontWeight: FontWeight.w600,
                        fontColor: AppColors.primary,
                      ),
                    ],
                  ),
                  SizedBox(height: 16.sdpSpace),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _badge(
                        '16',
                        'Total',
                        const Color(0xFFFFF0E6),
                        const Color(0xFFE65C00),
                      ),
                      _badge(
                        '14',
                        'Present',
                        const Color(0xFFE8F5E9),
                        const Color(0xFF2E7D32),
                      ),
                      _badge(
                        '1',
                        'Absent',
                        const Color(0xFFFFEBEE),
                        const Color(0xFFC62828),
                      ),
                      _badge(
                        '1',
                        AppStrings.paidLeave,
                        const Color(0xFFE3F2FD),
                        const Color(0xFF1565C0),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            for (final r in records) ...[
              Padding(
                padding: EdgeInsets.only(bottom: 12.sdpSpace),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.sdpRadius),
                  child: InkWell(
                    onTap: r['leave'] == true
                        ? null
                        : () => Navigator.pushNamed(
                            context,
                            AppRoutes.attendanceHistory,
                            arguments: {
                              'date': r['date'],
                              'in': r['in'],
                              'out': r['out'],
                              'hours': r['hours'],
                            },
                          ),
                    borderRadius: BorderRadius.circular(16.sdpRadius),
                    child: Container(
                      padding: EdgeInsets.all(16.sdpSpace),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.sdpRadius),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: r['leave'] == true
                          ? Row(
                              children: [
                                PText.title(
                                  r['date'] as String,
                                  fontWeight: FontWeight.w600,
                                  fontColor: AppColors.textDark,
                                ),
                                const Spacer(),
                                PText.subTitle(
                                  AppStrings.paidLeave,
                                  fontWeight: FontWeight.w600,
                                  fontColor: AppColors.primary,
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    PText.title(
                                      r['date'] as String,
                                      fontWeight: FontWeight.w600,
                                      fontColor: AppColors.textDark,
                                    ),
                                    const Spacer(),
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
                                SizedBox(height: 12.sdpSpace),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          PText.small(
                                            AppStrings.checkIn,
                                            fontColor: AppColors.textGrey,
                                          ),
                                          SizedBox(height: 4.sdpSpace),
                                          PText.subTitle(
                                            r['in'] as String,
                                            fontWeight: FontWeight.w600,
                                            fontColor: AppColors.textDark,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          PText.small(
                                            AppStrings.checkOut,
                                            fontColor: AppColors.textGrey,
                                          ),
                                          SizedBox(height: 4.sdpSpace),
                                          PText.subTitle(
                                            r['out'] as String,
                                            fontWeight: FontWeight.w600,
                                            fontColor: AppColors.textDark,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          PText.small(
                                            AppStrings.hours,
                                            fontColor: AppColors.textGrey,
                                          ),
                                          SizedBox(height: 4.sdpSpace),
                                          PText.subTitle(
                                            r['hours'] as String,
                                            fontWeight: FontWeight.w600,
                                            fontColor: AppColors.primary,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
            if (AttendanceStore.isCheckedIn) ...[
              SizedBox(height: 8.sdpSpace),
              SizedBox(
                width: double.infinity,
                height: 48.sdpSize,
                child: OutlinedButton(
                  onPressed: () async {
                    final selfieOk = await Navigator.pushNamed(
                      context,
                      AppRoutes.selfieCapture,
                    );
                    if (selfieOk != true || !context.mounted) return;

                    // Fetch incomplete tasks assigned directly or to the employee's branch
                    bool hasPending = false;
                    int totalPending = 0;
                    int dueTodayCount = 0;
                    int overdueCount = 0;
                    List<dynamic> pendingTasksList = [];

                    try {
                      final taskRes = await resolveTaskRepository().getCheckoutPendingTasks();
                      final data = taskRes['data'] as Map<String, dynamic>?;
                      if (data != null) {
                        hasPending = data['hasPendingTasks'] == true;
                        totalPending = (data['totalPending'] as num?)?.toInt() ?? 0;
                        dueTodayCount = (data['dueTodayCount'] as num?)?.toInt() ?? 0;
                        overdueCount = (data['overdueCount'] as num?)?.toInt() ?? 0;
                        pendingTasksList = (data['tasks'] as List<dynamic>?) ?? [];
                      }
                    } catch (_) {}

                    if (!context.mounted) return;

                    String? checkOutReason;

                    if (hasPending && totalPending > 0) {
                      final enteredReason = await TaskNotCompletedDialog.show(
                        context,
                        totalPending: totalPending,
                        dueTodayCount: dueTodayCount,
                        overdueCount: overdueCount,
                        tasks: pendingTasksList,
                      );
                      if (enteredReason == null || enteredReason.trim().isEmpty || !context.mounted) {
                        return;
                      }
                      checkOutReason = enteredReason.trim();
                    } else {
                      final confirmed = await CheckoutConfirmDialog.show(context);
                      if (confirmed != true || !context.mounted) return;
                    }

                    if (!mounted) return;
                    final now = TimeOfDay.now();
                    final t =
                        '${now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}';

                    try {
                      await resolveAttendanceRepository().checkOut(
                        reason: checkOutReason,
                        latitude: AttendanceStore.latitude,
                        longitude: AttendanceStore.longitude,
                      );
                      AttendanceStore.isCheckedIn = false;
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString())),
                        );
                      }
                      return;
                    }

                    if (!mounted) return;
                    await CheckedOutDialog.show(context, time: t);
                    if (mounted) setState(() {});
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.sdpRadius),
                    ),
                  ),
                  child: PText.title(
                    AppStrings.checkOut,
                    fontWeight: FontWeight.w700,
                    fontColor: AppColors.primary,
                  ),
                ),
              ),
            ],
            SizedBox(height: 16.sdpSpace),
          ],
        ),
      ),
    );
  }

  Widget _badge(String num, String label, Color bg, Color fg) {
    return Column(
      children: [
        Container(
          width: 48.sdpSize,
          height: 48.sdpSize,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12.sdpRadius),
          ),
          child: Center(
            child: PText.heading3(
              num,
              fontWeight: FontWeight.w800,
              fontColor: fg,
            ),
          ),
        ),
        SizedBox(height: 6.sdpSpace),
        PText.small(label, fontColor: AppColors.textGrey),
      ],
    );
  }
}
