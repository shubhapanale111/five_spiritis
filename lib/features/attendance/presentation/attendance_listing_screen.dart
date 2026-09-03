import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/utils/attendance_store.dart';
import '../presentation/attendance_dialogs.dart';

class AttendanceListingScreen extends StatelessWidget {
  const AttendanceListingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final records = [
      {'date': '18 Aug 2026', 'in': '09:02 AM', 'out': '06:05 PM', 'hours': '08h 03m', 'leave': false},
      {'date': '17 Aug 2026', 'in': '09:10 AM', 'out': '06:15 PM', 'hours': '08h 05m', 'leave': false},
      {'date': '16 Aug 2026', 'in': '09:10 AM', 'out': '06:15 PM', 'hours': '08h 05m', 'leave': false},
      {'date': '15 Aug 2026', 'in': '', 'out': '', 'hours': '', 'leave': true},
      {'date': '14 Aug 2026', 'in': '09:05 AM', 'out': '05:58 PM', 'hours': '07h 53m', 'leave': false},
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(
        title: 'Attendance',
        actions: [
          Container(
            width: 36.sdpSize,
            height: 36.sdpSize,
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.borderLight)),
            child: Center(child: SvgPicture.asset(AppAssets.calendar, width: 18.sdpIcon, height: 18.sdpIcon, colorFilter: const ColorFilter.mode(AppColors.textDark, BlendMode.srcIn))),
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
          Text('Your attendance history', style: AppFont.of(AppFontLevel.small, color: AppColors.textGrey)),
          SizedBox(height: 12.sdpSpace),
          // MonthSummaryCard
          Container(
            padding: EdgeInsets.all(16.sdpSpace),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.sdpRadius), boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2))]),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('August 2026', style: AppFont.of(AppFontLevel.title, weight: FontWeight.w700, color: AppColors.textDark)),
                const Spacer(),
                Text('This Month', style: AppFont.of(AppFontLevel.small, weight: FontWeight.w600, color: AppColors.primary)),
              ]),
              SizedBox(height: 16.sdpSpace),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _badge('16', 'Total', const Color(0xFFFFF0E6), const Color(0xFFE65C00)),
                _badge('14', 'Present', const Color(0xFFE8F5E9), const Color(0xFF2E7D32)),
                _badge('1', 'Absent', const Color(0xFFFFEBEE), const Color(0xFFC62828)),
                _badge('1', 'Paid Leave', const Color(0xFFE3F2FD), const Color(0xFF1565C0)),
              ]),
            ]),
          ),
          SizedBox(height: 16.sdpSpace),
          // Day records
          for (final r in records) ...[
            Container(
              margin: EdgeInsets.only(bottom: 12.sdpSpace),
              padding: EdgeInsets.all(16.sdpSpace),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.sdpRadius), border: Border.all(color: AppColors.borderLight), boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2))]),
              child: r['leave'] == true
                  ? Row(children: [
                      Text(r['date'] as String, style: AppFont.of(AppFontLevel.title, weight: FontWeight.w600, color: AppColors.textDark)),
                      const Spacer(),
                      Text('Paid Leave', style: AppFont.of(AppFontLevel.subTitle, weight: FontWeight.w600, color: AppColors.primary)),
                    ])
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Text(r['date'] as String, style: AppFont.of(AppFontLevel.title, weight: FontWeight.w600, color: AppColors.textDark)),
                        const Spacer(),
                        SvgPicture.asset(AppAssets.arrowRight, width: 16.sdpIcon, height: 16.sdpIcon, colorFilter: const ColorFilter.mode(AppColors.textGrey, BlendMode.srcIn)),
                      ]),
                      SizedBox(height: 12.sdpSpace),
                      Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Check In', style: AppFont.of(AppFontLevel.small, color: AppColors.textGrey)), SizedBox(height: 4.sdpSpace), Text(r['in'] as String, style: AppFont.of(AppFontLevel.subTitle, weight: FontWeight.w600, color: AppColors.textDark))])),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Check Out', style: AppFont.of(AppFontLevel.small, color: AppColors.textGrey)), SizedBox(height: 4.sdpSpace), Text(r['out'] as String, style: AppFont.of(AppFontLevel.subTitle, weight: FontWeight.w600, color: AppColors.textDark))])),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Hours', style: AppFont.of(AppFontLevel.small, color: AppColors.textGrey)), SizedBox(height: 4.sdpSpace), Text(r['hours'] as String, style: AppFont.of(AppFontLevel.subTitle, weight: FontWeight.w600, color: AppColors.primary))])),
                      ]),
                    ]),
            ),
          ],
          // Checkout action inside listing as well
          if (AttendanceStore.isCheckedIn) ...[
            SizedBox(height: 8.sdpSpace),
            SizedBox(
              width: double.infinity,
              height: 48.sdpSize,
              child: OutlinedButton(
                onPressed: () async {
                  final hasPending = DateTime.now().second % 2 == 0;
                  if (hasPending) {
                    final res = await showTaskNotCompletedDialog(context);
                    if (res == true && context.mounted) {
                      final now = TimeOfDay.now();
                      final t = '${now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}';
                      await showCheckedOutDialog(context, time: t);
                    }
                  } else {
                    final res = await showCheckoutConfirmDialog(context);
                    if (res == true && context.mounted) {
                      final now = TimeOfDay.now();
                      final t = '${now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod}:${now.minute.toString().padLeft(2, '0')} ${now.period == DayPeriod.am ? 'AM' : 'PM'}';
                      await showCheckedOutDialog(context, time: t);
                    }
                  }
                },
                style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.sdpRadius))),
                child: Text('Check Out', style: AppFont.of(AppFontLevel.title, weight: FontWeight.w700, color: AppColors.primary)),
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
    return Column(children: [
      Container(
        width: 48.sdpSize,
        height: 48.sdpSize,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12.sdpRadius)),
        child: Center(child: Text(num, style: AppFont.of(AppFontLevel.heading3, weight: FontWeight.w800, color: fg))),
      ),
      SizedBox(height: 6.sdpSpace),
      Text(label, style: AppFont.of(AppFontLevel.small, color: AppColors.textGrey)),
    ]);
  }
}
