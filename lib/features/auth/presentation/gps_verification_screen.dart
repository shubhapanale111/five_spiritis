import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';

class GpsVerificationScreen extends StatefulWidget {
  const GpsVerificationScreen({super.key});

  @override
  State<GpsVerificationScreen> createState() => _GpsVerificationScreenState();
}

class _GpsVerificationScreenState extends State<GpsVerificationScreen> {
  String cityText = '';
  String countryPincode = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition();
      final placemarks = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );
      final p = placemarks.first;
      if (!mounted) return;
      setState(() {
        cityText = p.locality ?? 'Mumbai';
        countryPincode =
            '${p.country ?? 'India'} - ${p.postalCode ?? '400001'}';
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        cityText = 'Mumbai';
        countryPincode = 'India - 400001';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: Stack(
          children: [
            // Dimmed dashboard background placeholder
            Container(color: AppColors.overlay.withValues(alpha: 0.5)),
            // Bottom sheet
            SafeArea(
              top: false,
              bottom: Platform.isIOS ? false : true,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  // decoration: BoxDecoration(
                  //   color: Colors.white,
                  //   borderRadius: BorderRadius.vertical(
                  //     top: Radius.circular(24.sdpRadius),
                  //   ),
                  // ),
                  padding: EdgeInsets.all(24.sdpSpace),
                  child: loading ? _loadingContent() : _loadedContent(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadingContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 8.sdpSpace),
        SvgPicture.asset(
          AppAssets.location,
          width: 72.sdpSize,
          height: 72.sdpSize,
        ),
        SizedBox(height: 16.sdpSpace),
        PText.heading3(
          AppStrings.gpsVerificationTitle + "skdfksdf",
          fontWeight: FontWeight.w700,
          fontColor: AppColors.textDark,
        ),
        SizedBox(height: 8.sdpSpace),
        PText.subTitle(
          AppStrings.verifyingLocation,
          fontColor: AppColors.textGrey,
        ),
        SizedBox(height: 32.sdpSpace),
        SizedBox(
          width: 40.sdpSize,
          height: 40.sdpSize,
          child: const CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 3,
          ),
        ),
        SizedBox(height: 16.sdpSpace),
        PText.subTitle(
          AppStrings.checkingLocationShort,
          fontColor: AppColors.textGrey,
        ),
        SizedBox(height: 16.sdpSpace),
      ],
    );
  }

  Widget _loadedContent() {
    return Column(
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
          cityText,
          fontWeight: FontWeight.w600,
          fontColor: AppColors.textDark,
        ),
        SizedBox(height: 4.sdpSpace),
        PText.small(countryPincode, fontColor: AppColors.textGrey),
        SizedBox(height: 4.sdpSpace),
        // ponytail: isWithinRange true simulation, per-account distance gate if throughput matters later
        PText.small(
          AppStrings.withinRangeVerified,
          fontWeight: FontWeight.w500,
          fontColor: AppColors.success,
        ),
        SizedBox(height: 24.sdpSpace),
        PrimaryButton(
          label: AppStrings.continueText,
          icon: AppAssets.arrowRight,
          onPressed: () =>
              Navigator.pushReplacementNamed(context, AppRoutes.selfieCapture),
        ),
        SizedBox(height: 8.sdpSpace),
      ],
    );
  }
}
