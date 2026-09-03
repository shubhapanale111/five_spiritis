import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/app_dialogs.dart';
import '../bloc/auth_bloc.dart';

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final _current = TextEditingController();
  final _newPin = TextEditingController();
  final _confirm = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _current.dispose();
    _newPin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _canSave => _current.text.length == 4 && _newPin.text.length == 4 && _confirm.text.length == 4;

  void _save(BuildContext ctx) {
    if (!_canSave) return;
    if (_newPin.text != _confirm.text) {
      setState(() => _localError = AppStrings.newPinsMismatch);
      return;
    }
    setState(() => _localError = null);
    ctx.read<AuthBloc>().add(PinChanged(_current.text, _newPin.text));
  }

  PinTheme _theme(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    // fill available width excluding scaffold/container paddings (16+16 + 36 separators)
    final fieldSize = ((screenW - 32 - 36) / 4).clamp(56.0, 84.0);
    return PinTheme(
      width: fieldSize,
      height: fieldSize,
      textStyle: AppFont.of(AppFontLevel.heading3, weight: FontWeight.w600, color: AppColors.textDark).copyWith(fontSize: fieldSize * 0.42),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12.sdpRadius),
        border: Border.all(color: AppColors.border),
      ),
    );
  }

  Widget _field(BuildContext context, String label, TextEditingController controller) {
    final base = _theme(context);
    final focused = base.copyWith(
      decoration: BoxDecoration(
        color: AppColors.tanLight,
        borderRadius: BorderRadius.circular(12.sdpRadius),
        border: Border.all(color: AppColors.primary, width: 1.5),
      ),
    );
    final error = base.copyWith(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12.sdpRadius),
        border: Border.all(color: AppColors.error, width: 1.5),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PText.small(label, fontWeight: FontWeight.w500, fontColor: AppColors.textGrey),
        SizedBox(height: 12.sdpSpace),
        Center(
          child: Pinput(
            length: 4,
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            obscureText: true,
            obscuringWidget: Text('•', style: TextStyle(fontSize: (base.width ?? 56) * 0.45, color: AppColors.textDark)),
            defaultPinTheme: base,
            focusedPinTheme: focused,
            errorPinTheme: error,
            separatorBuilder: (_) => SizedBox(width: 12.sdpSpace),
            onChanged: (_) => setState(() => _localError = null),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(),
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (c, s) {
          if (s.pinChanged) {
            showSuccessDialog(
              context: c,
              title: AppStrings.pinChangedSuccess,
              message: AppStrings.pinSaved,
              confirmText: AppStrings.done,
              onConfirm: () => Navigator.pop(c),
            );
          }
        },
        builder: (c, s) {
          final error = _localError ?? s.error;
          return Scaffold(
            backgroundColor: AppColors.scaffold,
            appBar: CommonAppBar(title: AppStrings.changePinTitle),
            body: SafeArea(
              top: false,
              bottom: Platform.isIOS ? false : true,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.sdpSpace),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16.sdpSpace),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12.sdpRadius),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.lock_outline, color: AppColors.primary, size: 22.sdpIcon),
                          SizedBox(width: 12.sdpSpace),
                          Expanded(child: PText.subTitle(AppStrings.updatePinBanner)),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.sdpSpace),
                    Container(
                      padding: EdgeInsets.all(16.sdpSpace),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16.sdpRadius),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _field(c, AppStrings.currentPinUpper, _current),
                          Divider(height: 28.sdpSpace, color: AppColors.borderLight),
                          _field(c, AppStrings.newPinUpper, _newPin),
                          Divider(height: 28.sdpSpace, color: AppColors.borderLight),
                          _field(c, AppStrings.confirmNewPinUpper, _confirm),
                          SizedBox(height: 16.sdpSpace),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.info_outline, color: AppColors.textGrey, size: 16.sdpIcon),
                              SizedBox(width: 6.sdpSpace),
                              Expanded(child: PText.small(AppStrings.pinHint, fontColor: AppColors.textGrey, height: 1.4)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (error != null) ...[
                      SizedBox(height: 12.sdpSpace),
                      PText.small(error, fontColor: AppColors.error),
                    ],
                    SizedBox(height: 24.sdpSpace),
                    PrimaryButton(label: AppStrings.save, enabled: _canSave && !s.loading, loading: s.loading, onPressed: () => _save(c)),
                    SizedBox(height: 16.sdpSpace),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
