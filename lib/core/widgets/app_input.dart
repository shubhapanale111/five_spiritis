import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../utils/sdp.dart';

/// TextField consistent with Figma (radius 8, focused border #C99D7B, error #FF3B30).
class AppInputField extends StatelessWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? prefixText;
  final String? suffixIcon;
  final String? errorText;
  final TextInputType? keyboardType;
  final int? maxLength;
  final bool obscure;
  final ValueChanged<String>? onChanged;

  const AppInputField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixText,
    this.suffixIcon,
    this.errorText,
    this.keyboardType,
    this.maxLength,
    this.obscure = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      obscureText: obscure,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: prefixText,
        suffixIcon: suffixIcon != null
            ? Padding(
                padding: EdgeInsets.only(right: 12.sdpSpace),
                child: SvgPicture.asset(
                  AppAssets.icon(suffixIcon!),
                  width: 16.sdpIcon,
                  height: 16.sdpIcon,
                  colorFilter: const ColorFilter.mode(AppColors.textGrey, BlendMode.srcIn),
                ),
              )
            : null,
        errorText: errorText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.sdpRadius)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.sdpRadius),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.sdpRadius),
          borderSide: const BorderSide(color: AppColors.borderFocused, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.sdpRadius),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
    );
  }
}
