import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../utils/sdp.dart';
import '../utils/p_text.dart';
import '../theme/app_font.dart';

class CommonTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final bool obscure;
  final Widget? prefix;
  final String? prefixText;
  final TextStyle? prefixStyle;
  final Widget? suffix;
  final int? maxLength;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  const CommonTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.validator,
    this.obscure = false,
    this.prefix,
    this.prefixText,
    this.prefixStyle,
    this.suffix,
    this.maxLength,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PText.medium(label),
        SizedBox(height: 6.sdpSpace),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          obscureText: obscure,
          maxLength: maxLength,
          maxLines: maxLines,
          onChanged: onChanged,
          style: AppFont.of(AppFontLevel.subTitle),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppFont.of(AppFontLevel.subTitle, color: AppColors.caption),
            // ponytail: icon-slot prefix renders ALWAYS (focused or not),
            // vertically centred, breathing room before the typed value.
            // (InputDecorator hides prefixText until focus — unusable here.)
            prefixIcon: (prefix == null && prefixText == null)
                ? null
                : Container(
                    width: 48,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.only(left: 12, right: 8),
                    child: prefix ?? Text(prefixText!, style: prefixStyle),
                  ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 48,
              minHeight: 48,
            ),
            suffixIcon: suffix,
            filled: true,
            fillColor: AppColors.white,
            contentPadding: EdgeInsets.symmetric(horizontal: 12.sdpSpace, vertical: 14.sdpSpace),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.sdpRadius), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8.sdpRadius), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8.sdpRadius), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8.sdpRadius), borderSide: const BorderSide(color: AppColors.error)),
            focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8.sdpRadius), borderSide: const BorderSide(color: AppColors.error, width: 1.5)),
            counterText: '',
          ),
        ),
      ],
    );
  }
}
