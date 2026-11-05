import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/cache/cache_helper.dart';
import '../../../core/cache/pref_keys.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/sdp.dart';
import '../../nfc_inventory/presentation/nfc_case_details_screen.dart';
import '../../nfc_inventory/services/nfc_auto_launcher.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
  }

  Future<void> _requestLocationPermission() async {
    // Request location permission before login
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Session restoration must not depend on location services.
      if (mounted) {
        await _decide();
      }
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      // Session restoration must not depend on location permissions.
      if (mounted) {
        await _decide();
      }
      return;
    }

    // Permission granted, proceed with normal flow
    _decide();
  }

  Future<void> _decide() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    if (NfcAutoLauncher.hasInitialTag) {
      final initialRecord = NfcAutoLauncher.consumeInitialRecord();
      if (initialRecord != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => NfcCaseDetailsScreen(
              caseRecord: initialRecord,
              isRecentlyScanned: true,
            ),
          ),
        );
        return;
      }
    }

    final token = CacheHelper.getString(PrefKeys.authToken);
    final pinVerified = CacheHelper.getBool(PrefKeys.pinVerified);
    if (token.isNotEmpty) {
      if (pinVerified) {
        Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.enterPin);
      }
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: Center(
        child: SvgPicture.asset(
          AppAssets.themeLogo,
          width: 120.sdpSize,
          height: 120.sdpSize,
        ),
      ),
    );
  }
}
