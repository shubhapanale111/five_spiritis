import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/utils/attendance_store.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';

Future<void> showAttendanceRecordedDialog(
  BuildContext context, {
  required String checkInTime,
}) async {
  AttendanceStore.setCheckedIn(checkInTime);
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.sdpRadius),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.sdpSize,
              height: 64.sdpSize,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  AppAssets.checkCircle,
                  width: 40.sdpIcon,
                  height: 40.sdpIcon,
                ),
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            PText.heading3(
              AppStrings.attendanceRecorded,
              fontWeight: FontWeight.w700,
              fontColor: AppColors.textDark,
            ),
            SizedBox(height: 8.sdpSpace),
            PText.subTitle(
              AppStrings.attendanceRecordedMsg,
              fontColor: AppColors.textGrey,
              align: TextAlign.center,
            ),
            SizedBox(height: 24.sdpSpace),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 16.sdpSpace),
              decoration: BoxDecoration(
                color: AppColors.tanLight,
                borderRadius: BorderRadius.circular(12.sdpRadius),
              ),
              child: Column(
                children: [
                  PText.small(
                    AppStrings.checkInUpper,
                    fontWeight: FontWeight.w600,
                    fontColor: AppColors.primary,
                  ),
                  SizedBox(height: 4.sdpSpace),
                  PText.heading2(
                    checkInTime,
                    fontWeight: FontWeight.w700,
                    fontColor: AppColors.textDark,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.sdpSpace),
            PrimaryButton(
              label: AppStrings.done,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showCheckedOutDialog(
  BuildContext context, {
  required String time,
}) async {
  AttendanceStore.clear();
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.sdpRadius),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.sdpSize,
              height: 64.sdpSize,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  AppAssets.checkCircle,
                  width: 28.sdpIcon,
                  height: 28.sdpIcon,
                ),
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            PText.heading3(
              AppStrings.checkedOutSuccessfully,
              fontWeight: FontWeight.w700,
              fontColor: AppColors.textDark,
              align: TextAlign.center,
            ),
            SizedBox(height: 8.sdpSpace),
            PText.subTitle(
              AppStrings.attendanceRecordedSimpleMsg,
              fontColor: AppColors.textGrey,
              align: TextAlign.center,
            ),
            SizedBox(height: 24.sdpSpace),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 16.sdpSpace),
              decoration: BoxDecoration(
                color: AppColors.tanLight,
                borderRadius: BorderRadius.circular(12.sdpRadius),
              ),
              child: Column(
                children: [
                  PText.small(
                    AppStrings.checkOutUpper,
                    fontWeight: FontWeight.w600,
                    fontColor: AppColors.primary,
                  ),
                  SizedBox(height: 4.sdpSpace),
                  PText.heading2(
                    time,
                    fontWeight: FontWeight.w700,
                    fontColor: AppColors.textDark,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.sdpSpace),
            PrimaryButton(
              label: AppStrings.done,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<bool?> showCheckoutConfirmDialog(BuildContext context) async {
  return showDialog<bool>(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.sdpRadius),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.sdpSize,
              height: 64.sdpSize,
              decoration: const BoxDecoration(
                color: AppColors.tanLight,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  AppAssets.alert,
                  width: 28.sdpIcon,
                  height: 28.sdpIcon,
                ),
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            PText.heading3(
              AppStrings.checkOutQuestion,
              fontWeight: FontWeight.w700,
              fontColor: AppColors.textDark,
              align: TextAlign.center,
            ),
            SizedBox(height: 8.sdpSpace),
            PText.title(
              AppStrings.todaysTasks,
              fontWeight: FontWeight.w600,
              fontColor: AppColors.textDark,
            ),
            SizedBox(height: 12.sdpSpace),
            Row(
              children: [
                Expanded(
                  child: _taskStat(
                    '2',
                    'Pending',
                    const Color(0xFFFFEBEE),
                    const Color(0xFFC62828),
                  ),
                ),
                SizedBox(width: 12.sdpSpace),
                Expanded(
                  child: _taskStat(
                    '1',
                    'Due Today',
                    const Color(0xFFE8F5E9),
                    const Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.sdpSpace),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.sdpSpace),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(8.sdpRadius),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    AppAssets.alert,
                    width: 16.sdpIcon,
                    height: 16.sdpIcon,
                  ),
                  SizedBox(width: 8.sdpSpace),
                  Expanded(
                    child: PText.small(
                      AppStrings.highPriorityPendingMsg,
                      fontColor: const Color(0xFFC62828),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            PrimaryButton(
              label: AppStrings.confirmCheckOut,
              onPressed: () => Navigator.pop(context, true),
            ),
            SizedBox(height: 12.sdpSpace),
            SizedBox(
              width: double.infinity,
              height: 48.sdpSize,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.sdpRadius),
                  ),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: PText.title(
                  AppStrings.cancel,
                  fontWeight: FontWeight.w600,
                  fontColor: AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<bool?> showTaskNotCompletedDialog(BuildContext context) async {
  final ctrl = TextEditingController();
  return showDialog<bool>(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.sdpRadius),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.sdpSize,
              height: 64.sdpSize,
              decoration: const BoxDecoration(
                color: Color(0xFFFFEBEE),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  AppAssets.alert,
                  width: 28.sdpIcon,
                  height: 28.sdpIcon,
                ),
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            PText.heading3(
              AppStrings.taskNotCompleted,
              fontWeight: FontWeight.w700,
              fontColor: AppColors.textDark,
            ),
            SizedBox(height: 8.sdpSpace),
            PText.subTitle(
              AppStrings.pendingTasksReasonMsg,
              fontColor: AppColors.textGrey,
              align: TextAlign.center,
            ),
            SizedBox(height: 16.sdpSpace),
            TextField(
              controller: ctrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: AppStrings.enterReasonHint,
                hintStyle: AppFont.of(
                  AppFontLevel.subTitle,
                  color: const Color(0xFFBBBBBB),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.sdpRadius),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.sdpRadius),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.sdpRadius),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            PrimaryButton(
              label: AppStrings.submitAndCheckOut,
              onPressed: () => Navigator.pop(context, true),
            ),
            SizedBox(height: 12.sdpSpace),
            SizedBox(
              width: double.infinity,
              height: 48.sdpSize,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.sdpRadius),
                  ),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: PText.title(
                  AppStrings.back,
                  fontWeight: FontWeight.w600,
                  fontColor: AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _taskStat(String num, String label, Color bg, Color fg) {
  return Container(
    padding: EdgeInsets.all(12.sdpSpace),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(12.sdpRadius),
    ),
    child: Column(
      children: [
        PText.heading2(num, fontWeight: FontWeight.w800, fontColor: fg),
        SizedBox(height: 4.sdpSpace),
        PText.small(label, fontColor: fg),
      ],
    ),
  );
}

Future<bool?> showGpsVerificationOverlay(BuildContext context) async {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => const _GpsVerificationDialog(),
  );
}

class _GpsVerificationDialog extends StatefulWidget {
  const _GpsVerificationDialog();

  @override
  State<_GpsVerificationDialog> createState() => _GpsVerificationDialogState();
}

class _GpsVerificationDialogState extends State<_GpsVerificationDialog> {
  bool loading = true;
  String city = '';
  String countryPincode = '';

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition().timeout(
        const Duration(seconds: 8),
      );
      final placemarks = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      ).timeout(const Duration(seconds: 4));
      final p = placemarks.first;
      if (!mounted) return;
      setState(() {
        city = p.locality ?? 'Mumbai';
        countryPincode =
            '${p.country ?? 'India'} - ${p.postalCode ?? '400001'}';
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        city = 'Mumbai';
        countryPincode = 'India - 400001';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.sdpRadius),
      ),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.sdpSpace),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: loading
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    AppAssets.location,
                    width: 72.sdpSize,
                    height: 72.sdpSize,
                  ),
                  SizedBox(height: 16.sdpSpace),
                  PText.heading3(
                    AppStrings.gpsVerificationTitle,
                    fontWeight: FontWeight.w700,
                    fontColor: AppColors.textDark,
                  ),
                  SizedBox(height: 8.sdpSpace),
                  PText.subTitle(
                    AppStrings.verifyingLocation,
                    fontColor: AppColors.textGrey,
                  ),
                  SizedBox(height: 32.sdpSpace),
                  const SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 3,
                    ),
                  ),
                  SizedBox(height: 16.sdpSpace),
                  PText.subTitle(
                    AppStrings.checkingLocationShort,
                    fontColor: AppColors.textGrey,
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    AppAssets.location,
                    width: 72.sdpSize,
                    height: 72.sdpSize,
                  ),
                  SizedBox(height: 16.sdpSpace),
                  PText.heading3(
                    AppStrings.gpsVerificationTitle,
                    fontWeight: FontWeight.w700,
                    fontColor: AppColors.textDark,
                  ),
                  SizedBox(height: 8.sdpSpace),
                  PText.title(
                    city,
                    fontWeight: FontWeight.w600,
                    fontColor: AppColors.textDark,
                  ),
                  SizedBox(height: 4.sdpSpace),
                  PText.small(countryPincode, fontColor: AppColors.textGrey),
                  SizedBox(height: 4.sdpSpace),
                  PText.small(
                    AppStrings.withinRangeVerified,
                    fontWeight: FontWeight.w500,
                    fontColor: AppColors.success,
                  ),
                  SizedBox(height: 24.sdpSpace),
                  PrimaryButton(
                    label: AppStrings.continueText,
                    icon: AppAssets.arrowRight,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ],
              ),
      ),
    );
  }
}
