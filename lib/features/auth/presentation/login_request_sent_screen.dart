import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pinput/pinput.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/theme/app_font_family.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/utils/toast_helper.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../bloc/auth_bloc.dart';
import '../../../core/constants/app_strings.dart';

class LoginRequestSentScreen extends StatefulWidget {
  final Map<String, String>? args;

  const LoginRequestSentScreen({super.key, this.args});

  @override
  State<LoginRequestSentScreen> createState() => _LoginRequestSentScreenState();
}

class _LoginRequestSentScreenState extends State<LoginRequestSentScreen> {
  final _pinCtrl = TextEditingController();
  Timer? _timer;
  int _seconds = 30;
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_seconds > 0) {
        if (mounted) setState(() => _seconds--);
      } else {
        _timer?.cancel();
      }
    });
  }

  void _resend() {
    _pinCtrl.clear();
    _showError = false;
    _startTimer();
    context.read<AuthBloc>().add(AuthClearError());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.args?['name'] ?? 'Rahul Sharma';
    final mobile = widget.args?['mobile'] ?? '9876543210';
    final device = widget.args?['device'] ?? 'DEV-2024-XK92';
    final displayMobile = '+91 $mobile';

    final screenW = MediaQuery.of(context).size.width;
    final fieldSize = ((screenW - 48 - 36) / 4).clamp(56.0, 84.0);
    final defaultTheme = PinTheme(
      width: fieldSize,
      height: fieldSize,
      textStyle: AppFont.of(
        AppFontLevel.heading3,
        weight: FontWeight.w600,
        color: AppColors.textDark,
      ).copyWith(fontSize: fieldSize * 0.38),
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
              // only react after verify click – handled in button
            },
            builder: (c, s) {
              final otpError = _showError ? s.error : null;
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.sdpSpace),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CommonAppBar(title: '', showBack: true),
                    SizedBox(height: 32.sdpSpace),
                    SvgPicture.asset(
                      AppAssets.themeLogo,
                      width: 90.sdpSize,
                      height: 90.sdpSize,
                    ),
                    SizedBox(height: 32.sdpSpace),
                    const PText(
                      'LOGIN REQUEST SENT',
                      level: AppFontLevel.heading2,
                      family: AppFontFamily.unbounded,
                      fontWeight: FontWeight.w800,
                    ),
                    SizedBox(height: 8.sdpSpace),
                    const PText(
                      'Your login request has been sent to the administrator.',
                      level: AppFontLevel.subTitle,
                      fontColor: AppColors.textGrey,
                    ),
                    SizedBox(height: 24.sdpSpace),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.sdpRadius),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadow,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.all(16.sdpSpace),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const PText(
                            'EMPLOYEE NAME',
                            level: AppFontLevel.small,
                            fontWeight: FontWeight.w500,
                            fontColor: Color(0xFF8A8A8A),
                          ),
                          SizedBox(height: 4.sdpSpace),
                          PText(
                            name,
                            level: AppFontLevel.title,
                            fontWeight: FontWeight.w600,
                          ),
                          Divider(
                            color: AppColors.borderLight,
                            height: 24.sdpSpace,
                          ),
                          const PText(
                            'EMPLOYEE MOBILE NUMBER',
                            level: AppFontLevel.small,
                            fontWeight: FontWeight.w500,
                            fontColor: Color(0xFF8A8A8A),
                          ),
                          SizedBox(height: 4.sdpSpace),
                          PText(
                            displayMobile,
                            level: AppFontLevel.title,
                            fontWeight: FontWeight.w600,
                          ),
                          Divider(
                            color: AppColors.borderLight,
                            height: 24.sdpSpace,
                          ),
                          const PText(
                            'DEVICE ID',
                            level: AppFontLevel.small,
                            fontWeight: FontWeight.w500,
                            fontColor: Color(0xFF8A8A8A),
                          ),
                          SizedBox(height: 4.sdpSpace),
                          PText(
                            device,
                            level: AppFontLevel.title,
                            fontWeight: FontWeight.w600,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.sdpSpace),
                    const PText(
                      'Enter the OTP shared by the administrator.',
                      level: AppFontLevel.subTitle,
                      fontColor: AppColors.textGrey,
                    ),
                    SizedBox(height: 16.sdpSpace),
                    Center(
                      child: Pinput(
                        length: 4,
                        controller: _pinCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        defaultPinTheme: defaultTheme,
                        focusedPinTheme: focusedTheme,
                        errorPinTheme: errorTheme,
                        separatorBuilder: (_) => SizedBox(width: 12.sdpSpace),
                        onChanged: (v) {
                          if (_showError) setState(() => _showError = false);
                          if (s.error != null)
                            c.read<AuthBloc>().add(AuthClearError());
                          setState(() {});
                        },
                      ),
                    ),
                    if (otpError != null) ...[
                      SizedBox(height: 8.sdpSpace),
                      Center(
                        child: PText(
                          otpError,
                          level: AppFontLevel.subTitle,
                          fontWeight: FontWeight.w600,
                          fontColor: AppColors.error,
                        ),
                      ),
                    ],
                    SizedBox(height: 24.sdpSpace),
                    if (_seconds > 0)
                      Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.sdpSpace,
                            vertical: 4.sdpSpace,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.tanLight,
                            borderRadius: BorderRadius.circular(20.sdpRadius),
                          ),
                          child: PText(
                            'Resend in 00:${_seconds.toString().padLeft(2, '0')}',
                            level: AppFontLevel.subTitle,
                            fontWeight: FontWeight.w600,
                            fontColor: AppColors.primary,
                          ),
                        ),
                      )
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const PText(
                            "Didn't receive the OTP? ",
                            level: AppFontLevel.subTitle,
                            fontColor: AppColors.textGrey,
                          ),
                          GestureDetector(
                            onTap: _resend,
                            child: const PText(
                              'Resend OTP',
                              level: AppFontLevel.subTitle,
                              fontWeight: FontWeight.w600,
                              fontColor: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    SizedBox(height: 24.sdpSpace),
                    ValueListenableBuilder(
                      valueListenable: _pinCtrl,
                      builder: (_, __, ___) {
                        final enabled = _pinCtrl.text.trim().length == 4;
                        return PrimaryButton(
                          label: AppStrings.verify,
                          enabled: enabled,
                          onPressed: enabled
                              ? () {
                                  setState(() => _showError = true);
                                  c.read<AuthBloc>().add(
                                    OtpVerified(_pinCtrl.text.trim()),
                                  );
                                  Future.delayed(
                                    const Duration(milliseconds: 150),
                                    () {
                                      final st = c.read<AuthBloc>().state;
                                      if (mounted &&
                                          st.error == null &&
                                          _pinCtrl.text.trim() == '1234') {
                                        Navigator.pushNamed(
                                          context,
                                          AppRoutes.createPin,
                                        );
                                      } else {
                                        setState(() {});
                                        if (mounted && st.error != null) {
                                          ToastHelper.show(
                                            context,
                                            st.error!,
                                            isError: true,
                                          );
                                        }
                                      }
                                    },
                                  );
                                }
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