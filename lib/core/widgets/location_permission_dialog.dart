import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../utils/p_text.dart';
import '../utils/sdp.dart';
import 'primary_button.dart';

/// Compulsory, singleton, non-dismissible until location granted.
/// Requests are ONLY user-initiated — Android rejects an auto re-request
/// loop ("only one permission request at a time").
class LocationPermissionDialog {
  LocationPermissionDialog._();

  static Future<bool?>? _active;

  static bool _granted(LocationPermission p) =>
      p == LocationPermission.whileInUse || p == LocationPermission.always;

  static Future<bool?> showMandatory(BuildContext context) async {
    try {
      final p = await Geolocator.checkPermission();
      debugPrint('[LocPerm] showMandatory checkPermission => $p');
      if (_granted(p)) return true;
    } catch (e) {
      debugPrint('[LocPerm] showMandatory checkPermission error => $e');
    }
    final active = _active;
    if (active != null) {
      debugPrint('[LocPerm] showMandatory reuse existing dialog');
      return active;
    }
    debugPrint('[LocPerm] showMandatory showing new dialog');
    final future = showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const PopScope(canPop: false, child: _LocationPermissionDialogBody()),
    );
    _active = future;
    try {
      return await future;
    } finally {
      _active = null;
    }
  }

  static Future<void> handleEnterPinFlow(BuildContext context) async {
    await showMandatory(context);
  }
}

class _LocationPermissionDialogBody extends StatefulWidget {
  const _LocationPermissionDialogBody();

  @override
  State<_LocationPermissionDialogBody> createState() =>
      _LocationPermissionDialogBodyState();
}

class _LocationPermissionDialogBodyState
    extends State<_LocationPermissionDialogBody>
    with WidgetsBindingObserver {
  LocationPermission? _last;
  bool _requesting = false;
  bool _permanent = false;

  static bool _granted(LocationPermission p) =>
      p == LocationPermission.whileInUse || p == LocationPermission.always;

  static String _permName(LocationPermission? p) {
    switch (p) {
      case LocationPermission.denied:
        return 'denied';
      case LocationPermission.deniedForever:
        return 'deniedForever';
      case LocationPermission.whileInUse:
        return 'whileInUse';
      case LocationPermission.always:
        return 'always';
      case LocationPermission.unableToDetermine:
        return 'unableToDetermine';
      case null:
        return 'null(notRequested)';
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    debugPrint('[LocPerm] initState => calling _check()');
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    debugPrint('[LocPerm] dispose');
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('[LocPerm] lifecycle => $state');
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    if (!mounted || _requesting) return;
    try {
      final p = await Geolocator.checkPermission();
      debugPrint('[LocPerm] _check => ${_permName(p)}');
      if (!mounted) return;
      if (_granted(p)) {
        debugPrint('[LocPerm] _check => granted, popping true');
        Navigator.pop(context, true);
        return;
      }
      // checkPermission reports "denied" on some OEMs (Realme/Oppo) even when
      // the permission is permanently blocked; latch the permanent flag so we
      // don't bounce back to the "Allow access" state after requestPermission
      // returned deniedForever.
      if (p == LocationPermission.deniedForever) _permanent = true;
      setState(() => _last = p);
    } catch (e) {
      debugPrint('[LocPerm] _check error => $e');
    }
  }

  Future<void> _request() async {
    if (_requesting) return;
    final isPermanent = _permanent || _last == LocationPermission.deniedForever;
    debugPrint(
      '[LocPerm] _request tapped | current=${_permName(_last)} '
      'permanent=$isPermanent(_permanent=$_permanent)',
    );
    setState(() => _requesting = true);
    try {
      if (isPermanent) {
        // Permanently denied -> requestPermission() is a silent no-op on this
        // OEM (returns deniedForever, no dialog). Go straight to settings.
        debugPrint('[LocPerm] _request permanent => openAppSettings');
        await Geolocator.openAppSettings();
        debugPrint('[LocPerm] _request returned from openAppSettings');
        return;
      }
      debugPrint('[LocPerm] _request => calling Geolocator.requestPermission()');
      final p = await Geolocator.requestPermission();
      debugPrint('[LocPerm] _request => result=${_permName(p)}');
      if (!mounted) return;
      if (_granted(p)) {
        debugPrint('[LocPerm] _request => granted, popping true');
        Navigator.pop(context, true);
        return;
      }
      setState(() => _last = p);
      if (p == LocationPermission.deniedForever) {
        // OS refused to show a dialog. Don't jump to settings behind an
        // "Allow access" label — latch the permanent state so the button
        // switches to "Open Settings"; THAT button opens settings.
        _permanent = true;
        debugPrint('[LocPerm] _request => deniedForever, latched _permanent=true');
      }
    } catch (e) {
      debugPrint('[LocPerm] _request error => $e');
      if (mounted) setState(() {});
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final permanentlyDenied =
        _permanent || _last == LocationPermission.deniedForever;
    final denied =
        _last == LocationPermission.denied ||
        _last == LocationPermission.deniedForever;
    final String subtitle;
    final String buttonLabel;
    if (permanentlyDenied) {
      subtitle =
          'Location permission is permanently blocked.\nTap Open Settings, enable it there, then come back — this dialog auto-closes.';
      buttonLabel = 'Open Settings';
    } else if (denied) {
      subtitle =
          'Location permission is mandatory.\nTap Allow access to grant it.';
      buttonLabel = AppStrings.allowAccess;
    } else {
      subtitle =
          'Location permission is compulsory. Please allow location access to continue.';
      buttonLabel = AppStrings.allowAccess;
    }
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.sdpRadius),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.sdpSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              AppAssets.location,
              width: 72.sdpSize,
              height: 72.sdpSize,
            ),
            SizedBox(height: 16.sdpSpace),
            PText.heading4(
              AppStrings.locationPermissionTitle,
              fontWeight: FontWeight.w700,
              fontColor: AppColors.textDark,
              align: TextAlign.center,
            ),
            SizedBox(height: 8.sdpSpace),
            PText.subTitle(
              subtitle,
              fontColor: AppColors.textGrey,
              align: TextAlign.center,
            ),
            SizedBox(height: 24.sdpSpace),
            PrimaryButton(
              label: buttonLabel,
              loading: _requesting,
              onPressed: _request,
            ),
          ],
        ),
      ),
    );
  }
}