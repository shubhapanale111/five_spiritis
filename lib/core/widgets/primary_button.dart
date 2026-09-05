import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../constants/app_colors.dart';
import '../utils/sdp.dart';
import '../utils/p_text.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool loading;
  final String? icon;
  final double? width;
  final bool iconLeading;
  final Color? backgroundColor;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.enabled = true,
    this.loading = false,
    this.icon,
    this.width,
    this.iconLeading = false,
    this.backgroundColor,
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
          backgroundColor: _isDisabled
              ? AppColors.border
              : (backgroundColor ?? AppColors.primary),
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
          mainAxisSize: MainAxisSize.max,
          children: [
            if (!loading && icon != null && iconLeading) ...[
              SvgPicture.asset(
                icon!,
                width: 20.sdpIcon,
                height: 20.sdpIcon,
              ),
              SizedBox(width: 8.sdpSpace),
            ],
            // ponytail: scaleDown only shrinks on overflow (e.g. 'Confirm & Submit' in half-width dialog buttons).
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: PText.title(label, fontWeight: FontWeight.w700, fontColor: _isDisabled ? AppColors.textGrey : Colors.white),
              ),
            ),
            if (loading) ...[
              SizedBox(width: 8.sdpSpace),
              SizedBox(
                height: 16.sdpSize,
                width: 16.sdpSize,
                child: CircularProgressIndicator(
                  color: AppColors.white,
                  strokeWidth: 2,
                ),
              ),
            ],
            if (!loading && icon != null && !iconLeading) ...[
              SizedBox(width: 8.sdpSpace),
              SvgPicture.asset(
                icon!,
                width: 20.sdpIcon,
                height: 20.sdpIcon,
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
          mainAxisSize: MainAxisSize.max,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: PText.title(label, fontWeight: FontWeight.w600),
              ),
            ),
            if (loading) ...[
              SizedBox(width: 8.sdpSpace),
              SizedBox(
                height: 16.sdpSize,
                width: 16.sdpSize,
                child: CircularProgressIndicator(
                  color: AppColors.textDark,
                  strokeWidth: 2,
                ),
              ),
            ],
            if (!loading && icon != null) ...[
              SizedBox(width: 8.sdpSpace),
              SvgPicture.asset(
                icon!,
                width: 20.sdpIcon,
                height: 20.sdpIcon,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
