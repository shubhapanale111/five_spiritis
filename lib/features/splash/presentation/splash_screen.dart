import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/cache/cache_helper.dart';
import '../../../core/cache/pref_keys.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/sdp.dart';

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
      // Location services are disabled - show error and navigate to welcome
      if (mounted) {
        await Future.delayed(const Duration(milliseconds: 800));
        Navigator.pushReplacementNamed(context, AppRoutes.welcome);
      }
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately
      if (mounted) {
        await Future.delayed(const Duration(milliseconds: 800));
        Navigator.pushReplacementNamed(context, AppRoutes.welcome);
      }
      return;
    }

    // Permission granted, proceed with normal flow
    _decide();
  }

  Future<void> _decide() async {
    await Future.delayed(const Duration(milliseconds: 800));
    final token = CacheHelper.getString(PrefKeys.authToken);
    final pinVerified = CacheHelper.getBool(PrefKeys.pinVerified);
    if (!mounted) return;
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
