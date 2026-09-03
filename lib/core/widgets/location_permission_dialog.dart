import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../utils/sdp.dart';
import 'primary_button.dart';
import '../utils/p_text.dart';
import '../constants/app_strings.dart';

class LocationPermissionDialog {
  LocationPermissionDialog._();

  static Future<LocationPermission> _safeCheck() async {
    try {
      return await Geolocator.checkPermission();
    } catch (_) {
      return LocationPermission.denied;
    }
  }

  // ponytail: keep for direct callers if needed
  static Future<LocationPermission> _safeRequest() async {
    try {
      return await Geolocator.requestPermission();
    } catch (_) {
      return LocationPermission.denied;
    }
  }

  // Flow for Enter PIN Continue: check -> if on direct dashboard, if off show dialog
  // Enable -> trigger permission -> wait for system dialog dismiss -> always go dashboard; Not now -> go dashboard
  static Future<void> handleEnterPinFlow(BuildContext context) async {
    final current = await _safeCheck();
    if (current == LocationPermission.whileInUse || current == LocationPermission.always) {
      return; // caller will go dashboard
    }
    // off -> show dialog; dialog itself handles permission request before popping
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LocationPermissionDialogBody(deniedForever: current == LocationPermission.deniedForever),
    );
    // Dialog already triggered permission and popped; caller goes dashboard regardless
  }

  static Future<bool> show(BuildContext context) async {
    var current = await _safeCheck();
    if (current == LocationPermission.whileInUse || current == LocationPermission.always) return true;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LocationPermissionDialogBody(deniedForever: current == LocationPermission.deniedForever),
    );
    // Dialog already handled permission request
    if (result != true) return false;
    final after = await _safeCheck();
    return after == LocationPermission.whileInUse || after == LocationPermission.always;
  }

  static Future<bool> showMandatory(BuildContext context) async {
    var current = await _safeCheck();
    if (current == LocationPermission.whileInUse || current == LocationPermission.always) return true;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LocationPermissionDialogBody(mandatory: true, deniedForever: current == LocationPermission.deniedForever),
    );
    if (result != true) return false;
    final after = await _safeCheck();
    return after == LocationPermission.whileInUse || after == LocationPermission.always;
  }
}

class _LocationPermissionDialogBody extends StatelessWidget {
  final bool mandatory;
  final bool deniedForever;
  const _LocationPermissionDialogBody({this.mandatory = false, this.deniedForever = false});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.sdpRadius)),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(AppAssets.location, width: 72.sdpSize, height: 72.sdpSize),
            PText.heading4(AppStrings.locationPermissionTitle, fontWeight: FontWeight.w700, fontColor: AppColors.textDark, align: TextAlign.center),
            SizedBox(height: 8.sdpSpace),
            PText.subTitle(deniedForever
                  ? 'Location permission is permanently denied. Please enable it from settings.'
                  : mandatory
                      ? 'Location permission is mandatory for check-in/check-out. Please enable location permission to continue.'
                      : 'We need your location to record attendance', fontColor: AppColors.textGrey, align: TextAlign.center),
            SizedBox(height: 24.sdpSpace),
            if (mandatory)
              PrimaryButton(
                label: deniedForever ? AppStrings.openSettings : AppStrings.enableLocation,
                onPressed: () async {
                  if (deniedForever) {
                    try { await Geolocator.openAppSettings(); } catch (_) {}
                  } else {
                    try { await Geolocator.requestPermission(); } catch (_) {}
                  }
                  if (context.mounted) Navigator.pop(context, true);
                },
              )
            else
              Column(
                children: [
                  PrimaryButton(
                    label: deniedForever ? AppStrings.openSettings : AppStrings.enableLocation,
                    onPressed: () async {
                      // Trigger system permission BEFORE dismissing dialog; wait for user action
                      if (deniedForever) {
                        try { await Geolocator.openAppSettings(); } catch (_) {}
                      } else {
                        try { await Geolocator.requestPermission(); } catch (_) {}
                      }
                      // Only dismiss after system dialog is handled
                      if (context.mounted) Navigator.pop(context, true);
                    },
                  ),
                  SizedBox(height: 12.sdpSpace),
                  SecondaryButton(
                    label: AppStrings.maybeLater,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}