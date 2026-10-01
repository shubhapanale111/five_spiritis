import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/managers/date_time_manager.dart';
import '../../../core/network/api_exception.dart';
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
  bool _loading = true;
  List<Map<String, dynamic>> _records = [];
  int _total = 0;
  int _present = 0;
  int _absent = 0;
  int _late = 0;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    try {
      final res = await resolveAttendanceRepository().getHistory();
      final data = res['data'];
      if (data != null && data['items'] != null) {
        final itemsList = data['items'] as List;
        int total = itemsList.length;
        int p = 0;
        int a = 0;
        int lateC = 0;

        List<Map<String, dynamic>> finalRecords = [];
        for (final item in itemsList) {
          final s = item['status']?.toString().toLowerCase() ?? 'absent';
          if (s == 'present') p++;
          else if (s == 'absent') a++;
          else if (s == 'late') { lateC++; p++; } // count late as present typically (or leave separate)
          else p++;

          final rawDate = item['date']?.toString() ?? '';
          String parsedDate = rawDate;
          if (rawDate.isNotEmpty) {
            parsedDate = DateTimeManager.instance.formatToIstDate(rawDate);
          }

          final rawIn = item['checkInTime']?.toString();
          final rawOut = item['checkOutTime']?.toString();

          finalRecords.add({
            'date': parsedDate,
            'in': rawIn != null && rawIn.isNotEmpty && rawIn != '--'
                ? DateTimeManager.instance.formatToIstTime(rawIn)
                : '',
            'out': rawOut != null && rawOut.isNotEmpty && rawOut != '--'
                ? DateTimeManager.instance.formatToIstTime(rawOut)
                : '',
            'hours': item['hoursWorked'] ?? '',
            'leave': s == 'absent',
            'status': item['status'],
            'selfieUrl': item['selfieUrl'] ?? '',
          });
        }
        if (mounted) {
          setState(() {
            _loading = false;
            _records = finalRecords;
            _total = total;
            _present = p;
            _absent = a;
            _late = lateC;
          });
        }
      } else {
        if (mounted) setState(() => _loading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(
        title: AppStrings.attendanceTitle,
        subtitle: AppStrings.attendanceHistory,
        actions: [
          IgnorePointer(
            child: SvgPicture.asset(
              AppAssets.calendar,
              width: 35.sdpIcon,
              height: 35.sdpIcon,
            ),
          ),
          SizedBox(width: 12.sdpSpace),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : ListView(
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
                              '$_total',
                              'Total',
                              const Color(0xFFFFF0E6),
                              const Color(0xFFE65C00),
                            ),
                            _badge(
                              '$_present',
                              'Present',
                              const Color(0xFFE8F5E9),
                              const Color(0xFF2E7D32),
                            ),
                            _badge(
                              '$_late',
                              'Late',
                              const Color(0xFFFFF3E0),
                              const Color(0xFFEF6C00),
                            ),
                            _badge(
                              '$_absent',
                              'Absent',
                              const Color(0xFFFFEBEE),
                              const Color(0xFFC62828),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.sdpSpace),
                  for (final r in _records) ...[
                    Padding(
                      padding: EdgeInsets.only(bottom: 12.sdpSpace),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.sdpRadius),
                        child: InkWell(
                          onTap: r['in'] == ''
                              ? null
                              : () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.attendanceHistory,
                                  arguments: {
                                    'date': r['date'],
                                    'in': r['in'],
                                    'out': r['out'],
                                    'hours': r['hours'],
                                    'checkInImage': r['selfieUrl'],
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
                                  r['status']?.toString().toUpperCase() ?? 'ABSENT',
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
            if (!AttendanceStore.isCheckedIn) ...[
              SizedBox(height: 8.sdpSpace),
              SizedBox(
                width: double.infinity,
                height: 48.sdpSize,
                child: ElevatedButton(
                  onPressed: () async {
                    final selfieResult = await Navigator.pushNamed(
                      context,
                      AppRoutes.selfieCapture,
                    );
                    if (selfieResult == null || selfieResult is! String || selfieResult.isEmpty) return;
                    if (!context.mounted) return;
                    final pos = await GpsVerificationDialog.show(context);
                    if (pos == null || !context.mounted) return;
                    AttendanceStore.setCoordinates(pos.latitude, pos.longitude);

                    String? selfieUrl;
                    try {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Uploading selfie...'), duration: Duration(seconds: 1)),
                      );
                      selfieUrl = await resolveAttendanceRepository().uploadSelfie(selfieResult);
                      if (selfieUrl == null) throw Exception('No URL returned');
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(mapError(e))),
                        );
                      }
                      return;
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
                    } catch (_) {}
                    if (!context.mounted) return;
                    await AttendanceRecordedDialog.show(context, checkInTime: timeStr);
                    if (context.mounted) setState(() {});
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.sdpRadius),
                    ),
                  ),
                  child: PText.title(
                    AppStrings.checkIn,
                    fontWeight: FontWeight.w700,
                    fontColor: Colors.white,
                  ),
                ),
              ),
            ] else ...[
              SizedBox(height: 8.sdpSpace),
              SizedBox(
                width: double.infinity,
                height: 48.sdpSize,
                child: OutlinedButton(
                    onPressed: () async {
                    final selfieResult = await Navigator.pushNamed(
                      context,
                      AppRoutes.selfieCapture,
                    );
                    if (selfieResult == null || selfieResult is! String || selfieResult.isEmpty) return;
                    if (!context.mounted) return;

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
                    final t =
                        DateTimeManager.instance.currentIstTimeString;

                    try {
                      await resolveAttendanceRepository().checkOut(
                        reason: checkOutReason,
                        latitude: AttendanceStore.latitude,
                        longitude: AttendanceStore.longitude,
                      );
                      AttendanceStore.setCheckedOut(t);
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
