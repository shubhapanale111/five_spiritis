import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pinput/pinput.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/cache/cache_helper.dart';
import '../../../core/cache/pref_keys.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';
import '../bloc/auth_bloc.dart';

class CreatePinScreen extends StatefulWidget {
  const CreatePinScreen({super.key});

  @override
  State<CreatePinScreen> createState() => _CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
  final _pin1 = TextEditingController();
  final _pin2 = TextEditingController();
  String? _localError;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    debugPrint('[CreatePin] accessToken: ${CacheHelper.getString(PrefKeys.authToken)}');
  }

  @override
  void dispose() {
    _pin1.dispose();
    _pin2.dispose();
    super.dispose();
  }

  void _validateAndCreate(BuildContext c) {
    final a = _pin1.text.trim();
    final b = _pin2.text.trim();
    if (a.length != 4 || b.length != 4) {
      setState(() => _localError = 'Enter 4-digit PIN in both fields');
      return;
    }
    if (a != b) {
      setState(() => _localError = 'PINs do not match');
      return;
    }
    setState(() => _localError = null);
    c.read<AuthBloc>().add(PinCreated(a));
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final fieldSize = ((screenW - 48 - 36) / 4).clamp(56.0, 84.0);
    final defaultTheme = PinTheme(
      width: fieldSize,
      height: fieldSize,
      textStyle: AppFont.of(
        AppFontLevel.heading3,
        weight: FontWeight.w600,
        color: AppColors.textDark,
      ).copyWith(fontSize: (fieldSize * 0.42)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sdpRadius),
        border: Border.all(color: AppColors.border),
      ),
    );
    final focusedTheme = defaultTheme.copyWith(
      decoration: BoxDecoration(
        color: AppColors.tanLight,
        borderRadius: BorderRadius.circular(12.sdpRadius),
        border: Border.all(color: AppColors.primary, width: 1.5),
      ),
    );
    final errorTheme = defaultTheme.copyWith(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.sdpRadius),
        border: Border.all(color: AppColors.error, width: 1.5),
      ),
    );

    return BlocProvider(
      create: (_) => AuthBloc(),
      child: Scaffold(
        backgroundColor: AppColors.scaffold,
        body: SafeArea(
          top: false,
          bottom: Platform.isIOS ? false : true,
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (c, s) {
              if (s.pinCreated)
                Navigator.pushReplacementNamed(c, AppRoutes.enterPin);
            },
            builder: (c, s) {
              final error = _localError ?? s.error;
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.sdpSpace),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 70.sdpSpace),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: SvgPicture.asset(
                        AppAssets.arrowLeft,
                        width: 40.sdpSize,
                        height: 40.sdpSize,
                      ),
                    ),
                    SizedBox(height: 24.sdpSpace),
                    const PText(
                      AppStrings.createPinTitle,
                      level: AppFontLevel.heading2,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: 8.sdpSpace),
                    const PText(
                      'Create a 4-digit Security PIN for future app access.',
                      level: AppFontLevel.subTitle,
                      fontColor: AppColors.textGrey,
                    ),
                    SizedBox(height: 32.sdpSpace),
                    Row(
                      children: [
                        const PText(
                          'ENTER PIN',
                          level: AppFontLevel.small,
                          fontWeight: FontWeight.w500,
                          fontColor: Color(0xFF8A8A8A),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => setState(() => _obscure = !_obscure),
                          child: Icon(
                            _obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20.sdpIcon,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.sdpSpace),
                    Center(
                      child: Pinput(
                        length: 4,
                        controller: _pin1,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        obscureText: _obscure,
                        obscuringWidget: Text(
                          '•',
                          style: TextStyle(
                            fontSize: fieldSize * 0.45,
                            color: AppColors.textDark,
                          ),
                        ),
                        defaultPinTheme: defaultTheme,
                        focusedPinTheme: focusedTheme,
                        errorPinTheme: errorTheme,
                        separatorBuilder: (_) => SizedBox(width: 12.sdpSpace),
                        onChanged: (_) => setState(() => _localError = null),
                      ),
                    ),
                    SizedBox(height: 32.sdpSpace),
                    const PText(
                      'CONFIRM PIN',
                      level: AppFontLevel.small,
                      fontWeight: FontWeight.w500,
                      fontColor: Color(0xFF8A8A8A),
                    ),
                    SizedBox(height: 12.sdpSpace),
                    Center(
                      child: Pinput(
                        length: 4,
                        controller: _pin2,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        obscureText: true,
                        obscuringWidget: Text(
                          '•',
                          style: TextStyle(
                            fontSize: fieldSize * 0.45,
                            color: AppColors.textDark,
                          ),
                        ),
                        defaultPinTheme: defaultTheme,
                        focusedPinTheme: focusedTheme,
                        errorPinTheme: errorTheme,
                        separatorBuilder: (_) => SizedBox(width: 12.sdpSpace),
                        onChanged: (_) => setState(() => _localError = null),
                      ),
                    ),
                    if (error != null) ...[
                      SizedBox(height: 16.sdpSpace),
                      PText(
                        error,
                        level: AppFontLevel.small,
                        fontColor: AppColors.error,
                      ),
                    ],
                    SizedBox(height: 32.sdpSpace),
                    Builder(
                      builder: (_) {
                        final a = _pin1.text.trim();
                        final b = _pin2.text.trim();
                        final enabled =
                            a.length == 4 && b.length == 4 && a == b;
                        return PrimaryButton(
                          label: AppStrings.createPinButton,
                          enabled: enabled,
                          onPressed: enabled
                              ? () => _validateAndCreate(c)
                              : null,
                        );
                      },
                    ),
                    SizedBox(height: 24.sdpSpace),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
