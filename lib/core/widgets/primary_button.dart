import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../constants/app_colors.dart';
import '../theme/app_font.dart';
import '../utils/sdp.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool loading;
  final String? icon;
  final double? width;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.enabled = true,
    this.loading = false,
    this.icon,
    this.width,
  });

  bool get _isDisabled => !enabled || loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: 48.sdpSize,
      child: ElevatedButton(
        onPressed: _isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isDisabled ? AppColors.border : AppColors.primary,
          foregroundColor: _isDisabled ? AppColors.textGrey : Colors.white,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textGrey,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.sdpRadius),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading) ...[
              SizedBox(
                height: 16.sdpSize,
                width: 16.sdpSize,
                child: CircularProgressIndicator(
                  color: AppColors.white,
                  strokeWidth: 2,
                ),
              ),
              SizedBox(width: 8.sdpSpace),
            ],
            Text(
              label,
              style: AppFont.of(AppFontLevel.title, weight: FontWeight.w700),
            ),
            if (!loading && icon != null) ...[
              SizedBox(width: 8.sdpSpace),
              SvgPicture.asset(
                icon!,
                width: 20.sdpIcon,
                height: 20.sdpIcon,
                colorFilter: ColorFilter.mode(
                  _isDisabled ? AppColors.textGrey : AppColors.white,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool loading;
  final String? icon;

  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.enabled = true,
    this.loading = false,
    this.icon,
  });

  bool get _isDisabled => !enabled || loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48.sdpSize,
      child: OutlinedButton(
        onPressed: _isDisabled ? null : onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: _isDisabled ? AppColors.border : AppColors.border,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.sdpRadius),
          ),
          foregroundColor: AppColors.textDark,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading) ...[
              SizedBox(
                height: 16.sdpSize,
                width: 16.sdpSize,
                child: CircularProgressIndicator(
                  color: AppColors.textDark,
                  strokeWidth: 2,
                ),
              ),
              SizedBox(width: 8.sdpSpace),
            ],
            Text(
              label,
              style: AppFont.of(AppFontLevel.title, weight: FontWeight.w600),
            ),
            if (!loading && icon != null) ...[
              SizedBox(width: 8.sdpSpace),
              SvgPicture.asset(
                icon!,
                width: 20.sdpIcon,
                height: 20.sdpIcon,
                colorFilter: const ColorFilter.mode(
                  AppColors.textDark,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
