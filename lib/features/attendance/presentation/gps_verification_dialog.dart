import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/location_permission_dialog.dart';
import '../../../core/widgets/primary_button.dart';

// ponytail: silent auto-verify, no location displayed to user (feedback).
// Returns the raw Position (null on permission-denied / failure / cancel);
// geofence distance check is deferred to server-side API.
class GpsVerificationDialog extends StatefulWidget {
  const GpsVerificationDialog({super.key});

  static Future<Position?> show(BuildContext context) {
    return showDialog<Position>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => const GpsVerificationDialog(),
    );
  }

  @override
  State<GpsVerificationDialog> createState() => _GpsVerificationDialogState();
}

class _GpsVerificationDialogState extends State<GpsVerificationDialog> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final perm = await Geolocator.checkPermission();
      if (perm != LocationPermission.whileInUse &&
          perm != LocationPermission.always) {
        final granted = await LocationPermissionDialog.showMandatory(context);
        if (granted != true || !mounted) return;
      }
      final pos = await Geolocator.getCurrentPosition().timeout(
        const Duration(seconds: 12),
      );
      if (!mounted) return;
      Navigator.pop(context, pos);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppStrings.locationVerificationFailed;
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
        child: Column(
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
            if (_loading) ...[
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
            ] else ...[
              SizedBox(height: 8.sdpSpace),
              PText.subTitle(
                _error ?? AppStrings.locationVerificationFailed,
                fontColor: AppColors.error,
                align: TextAlign.center,
              ),
              SizedBox(height: 24.sdpSpace),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, null),
                      child: PText(
                        AppStrings.cancel,
                        level: AppFontLevel.title,
                        fontColor: AppColors.textGrey,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.sdpSpace),
                  Expanded(
                    child: PrimaryButton(
                      label: AppStrings.retry,
                      onPressed: _locate,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}