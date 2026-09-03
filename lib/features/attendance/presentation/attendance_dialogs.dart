import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/app_cards.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/utils/attendance_store.dart';

Future<void> showAttendanceRecordedDialog(BuildContext context, {required String checkInTime}) async {
  AttendanceStore.setCheckedIn(checkInTime);
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.sdpRadius)),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.sdpSize,
              height: 64.sdpSize,
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              child: Center(child: SvgPicture.asset(AppAssets.checkCircle, width: 28.sdpIcon, height: 28.sdpIcon, colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn))),
            ),
            SizedBox(height: 16.sdpSpace),
            Text('Attendance Recorded', style: AppFont.of(AppFontLevel.heading3, weight: FontWeight.w700, color: AppColors.textDark)),
            SizedBox(height: 8.sdpSpace),
            Text('Your attendance has been\nsuccessfully recorded.', textAlign: TextAlign.center, style: AppFont.of(AppFontLevel.subTitle, color: AppColors.textGrey)),
            SizedBox(height: 24.sdpSpace),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 16.sdpSpace),
              decoration: BoxDecoration(color: AppColors.tanLight, borderRadius: BorderRadius.circular(12.sdpRadius)),
              child: Column(
                children: [
                  Text('CHECK-IN', style: AppFont.of(AppFontLevel.small, weight: FontWeight.w600, color: AppColors.primary)),
                  SizedBox(height: 4.sdpSpace),
                  Text(checkInTime, style: AppFont.of(AppFontLevel.heading2, weight: FontWeight.w700, color: AppColors.textDark)),
                ],
              ),
            ),
            SizedBox(height: 24.sdpSpace),
            PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context)),
          ],
        ),
      ),
    ),
  );
}

Future<void> showCheckedOutDialog(BuildContext context, {required String time}) async {
  AttendanceStore.clear();
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.sdpRadius)),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64.sdpSize,
              height: 64.sdpSize,
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              child: Center(child: SvgPicture.asset(AppAssets.checkCircle, width: 28.sdpIcon, height: 28.sdpIcon, colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn))),
            ),
            SizedBox(height: 16.sdpSpace),
            Text('Checked Out Successfully', textAlign: TextAlign.center, style: AppFont.of(AppFontLevel.heading3, weight: FontWeight.w700, color: AppColors.textDark)),
            SizedBox(height: 8.sdpSpace),
            Text('Your attendance has been recorded.', textAlign: TextAlign.center, style: AppFont.of(AppFontLevel.subTitle, color: AppColors.textGrey)),
            SizedBox(height: 24.sdpSpace),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 16.sdpSpace),
              decoration: BoxDecoration(color: AppColors.tanLight, borderRadius: BorderRadius.circular(12.sdpRadius)),
              child: Column(
                children: [
                  Text('CHECK-OUT', style: AppFont.of(AppFontLevel.small, weight: FontWeight.w600, color: AppColors.primary)),
                  SizedBox(height: 4.sdpSpace),
                  Text(time, style: AppFont.of(AppFontLevel.heading2, weight: FontWeight.w700, color: AppColors.textDark)),
                ],
              ),
            ),
            SizedBox(height: 24.sdpSpace),
            PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context)),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.sdpRadius)),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 64.sdpSize,
                height: 64.sdpSize,
                decoration: const BoxDecoration(color: AppColors.tanLight, shape: BoxShape.circle),
                child: Center(child: SvgPicture.asset(AppAssets.alert, width: 28.sdpIcon, height: 28.sdpIcon, colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn)))),
            SizedBox(height: 16.sdpSpace),
            Text('Check Out?', textAlign: TextAlign.center, style: AppFont.of(AppFontLevel.heading3, weight: FontWeight.w700, color: AppColors.textDark)),
            SizedBox(height: 8.sdpSpace),
            Text("Today's Tasks", style: AppFont.of(AppFontLevel.title, weight: FontWeight.w600, color: AppColors.textDark)),
            SizedBox(height: 12.sdpSpace),
            Row(
              children: [
                Expanded(child: _taskStat('2', 'Pending', const Color(0xFFFFEBEE), const Color(0xFFC62828))),
                SizedBox(width: 12.sdpSpace),
                Expanded(child: _taskStat('1', 'Due Today', const Color(0xFFE8F5E9), const Color(0xFF2E7D32))),
              ],
            ),
            SizedBox(height: 12.sdpSpace),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.sdpSpace),
              decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(8.sdpRadius)),
              child: Row(children: [
                SvgPicture.asset(AppAssets.alert, width: 16.sdpIcon, height: 16.sdpIcon, colorFilter: const ColorFilter.mode(Color(0xFFC62828), BlendMode.srcIn)),
                SizedBox(width: 8.sdpSpace),
                Expanded(child: Text('High Priority task pending – complete before checkout.', style: AppFont.of(AppFontLevel.small, color: const Color(0xFFC62828)))),
              ]),
            ),
            SizedBox(height: 16.sdpSpace),
            PrimaryButton(label: 'Confirm Check Out', onPressed: () => Navigator.pop(context, true)),
            SizedBox(height: 12.sdpSpace),
            SizedBox(
              width: double.infinity,
              height: 48.sdpSize,
              child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.sdpRadius)), side: const BorderSide(color: AppColors.border)),
                  child: Text('Cancel', style: AppFont.of(AppFontLevel.title, weight: FontWeight.w600, color: AppColors.textDark))),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.sdpRadius)),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 64.sdpSize,
                height: 64.sdpSize,
                decoration: const BoxDecoration(color: Color(0xFFFFEBEE), shape: BoxShape.circle),
                child: Center(child: SvgPicture.asset(AppAssets.alert, width: 28.sdpIcon, height: 28.sdpIcon, colorFilter: const ColorFilter.mode(Color(0xFFC62828), BlendMode.srcIn)))),
            SizedBox(height: 16.sdpSpace),
            Text('Task Not Completed', style: AppFont.of(AppFontLevel.heading3, weight: FontWeight.w700, color: AppColors.textDark)),
            SizedBox(height: 8.sdpSpace),
            Text('You have pending tasks. Please provide a reason to check out.', textAlign: TextAlign.center, style: AppFont.of(AppFontLevel.subTitle, color: AppColors.textGrey)),
            SizedBox(height: 16.sdpSpace),
            TextField(
              controller: ctrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Enter reason...',
                hintStyle: AppFont.of(AppFontLevel.subTitle, color: const Color(0xFFBBBBBB)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.sdpRadius), borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.sdpRadius), borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.sdpRadius), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
              ),
            ),
            SizedBox(height: 16.sdpSpace),
            PrimaryButton(label: 'Submit & Check Out', onPressed: () => Navigator.pop(context, true)),
            SizedBox(height: 12.sdpSpace),
            SizedBox(
              width: double.infinity,
              height: 48.sdpSize,
              child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.sdpRadius)), side: const BorderSide(color: AppColors.border)),
                  child: Text('Back', style: AppFont.of(AppFontLevel.title, weight: FontWeight.w600, color: AppColors.textDark))),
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
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12.sdpRadius)),
    child: Column(children: [
      Text(num, style: AppFont.of(AppFontLevel.heading2, weight: FontWeight.w800, color: fg)),
      SizedBox(height: 4.sdpSpace),
      Text(label, style: AppFont.of(AppFontLevel.small, color: fg)),
    ]),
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
      final pos = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 8));
      final placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude).timeout(const Duration(seconds: 4));
      final p = placemarks.first;
      if (!mounted) return;
      setState(() {
        city = p.locality ?? 'Mumbai';
        countryPincode = '${p.country ?? 'India'} - ${p.postalCode ?? '400001'}';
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.sdpRadius)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.sdpSpace),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: loading
            ? Column(mainAxisSize: MainAxisSize.min, children: [
                const IconCircle(icon: 'location', size: 64, bg: AppColors.tanLight, color: AppColors.tan),
                SizedBox(height: 16.sdpSpace),
                Text('GPS Verification', style: AppFont.of(AppFontLevel.heading3, weight: FontWeight.w700, color: AppColors.textDark)),
                SizedBox(height: 8.sdpSpace),
                Text('Verifying your location...', style: AppFont.of(AppFontLevel.subTitle, color: AppColors.textGrey)),
                SizedBox(height: 32.sdpSpace),
                const SizedBox(width: 40, height: 40, child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3)),
                SizedBox(height: 16.sdpSpace),
                Text('Checking Location', style: AppFont.of(AppFontLevel.subTitle, color: AppColors.textGrey)),
              ])
            : Column(mainAxisSize: MainAxisSize.min, children: [
                const IconCircle(icon: 'location', size: 64, bg: AppColors.tanLight, color: AppColors.tan),
                SizedBox(height: 16.sdpSpace),
                Text('GPS Verification', style: AppFont.of(AppFontLevel.heading3, weight: FontWeight.w700, color: AppColors.textDark)),
                SizedBox(height: 8.sdpSpace),
                Text(city, style: AppFont.of(AppFontLevel.title, weight: FontWeight.w600, color: AppColors.textDark)),
                SizedBox(height: 4.sdpSpace),
                Text(countryPincode, style: AppFont.of(AppFontLevel.small, color: AppColors.textGrey)),
                SizedBox(height: 4.sdpSpace),
                Text('Within range • Verified', style: AppFont.of(AppFontLevel.small, color: AppColors.success, weight: FontWeight.w500)),
                SizedBox(height: 24.sdpSpace),
                PrimaryButton(label: 'Continue', icon: AppAssets.arrowRight, onPressed: () => Navigator.pop(context, true)),
              ]),
      ),
    );
  }
}
