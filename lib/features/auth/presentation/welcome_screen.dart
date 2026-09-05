import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/cache/cache_helper.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/theme/app_font_family.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/primary_button.dart';
import '../bloc/auth_bloc.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _ctrl = TextEditingController();
  bool _valid = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      final valid = _ctrl.text.trim().length == 10;
      if (valid != _valid) setState(() => _valid = valid);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(),
      child: Scaffold(
        backgroundColor: AppColors.scaffold,
        body: SafeArea(
          top: false,
          bottom: Platform.isIOS ? false : true,
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (c, s) {
              if (s.otpSent) {
                CacheHelper.getOrCreateDeviceId().then((deviceId) {
                  if (!c.mounted) return;
                  Navigator.pushNamed(
                    c,
                    AppRoutes.loginRequestSent,
                    arguments: {
                        'mobileNumber': _ctrl.text,
                      'name': '',
                      'device': deviceId,
                    },
                  );
                });
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (c.mounted) c.read<AuthBloc>().add(AuthReset());
                });
              }
            },
            builder: (c, s) {
              final errorText = s.error;
              final isRedError = errorText != null;
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.sdpSpace),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 100.sdpSpace),
                    SvgPicture.asset(
                      AppAssets.themeLogo,
                      width: 100.sdpSize,
                      height: 100.sdpSize,
                    ),
                    SizedBox(height: 32.sdpSpace),
                    const PText(
                      'WELCOME',
                      level: AppFontLevel.heading1,
                      family: AppFontFamily.unbounded,
                      fontWeight: FontWeight.w800,
                    ),
                    SizedBox(height: 8.sdpSpace),
                    const PText(
                      'Enter your registered mobile number',
                      level: AppFontLevel.subTitle,
                      fontColor: AppColors.textGrey,
                    ),
                    SizedBox(height: 32.sdpSpace),
                    const PText(
                      'MOBILE NUMBER',
                      level: AppFontLevel.small,
                      fontWeight: FontWeight.w500,
                      fontColor: Color(0xFF8A8A8A),
                    ),
                    SizedBox(height: 8.sdpSpace),
                    TextField(
                      controller: _ctrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      maxLength: 10,
                      style: AppFont.of(
                        AppFontLevel.title,
                        color: AppColors.textDark,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: AppStrings.mobileHint,
                        hintStyle: AppFont.of(
                          AppFontLevel.title,
                          color: const Color(0xFFBBBBBB),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.sdpSpace,
                          vertical: 16.sdpSpace,
                        ),
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(
                            left: 16.sdpSpace,
                            right: 8.sdpSpace,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PText.title(AppStrings.plus91, fontWeight: FontWeight.w600, fontColor: AppColors.textDark),
                              SizedBox(width: 6.sdpSpace),
                              Container(
                                width: 1,
                                height: 18.sdpSize,
                                color: AppColors.border,
                              ),
                              SizedBox(width: 8.sdpSpace),
                            ],
                          ),
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 0,
                          minHeight: 0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.sdpRadius),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.sdpRadius),
                          borderSide: BorderSide(
                            color: isRedError
                                ? AppColors.error
                                : AppColors.border,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.sdpRadius),
                          borderSide: BorderSide(
                            color: isRedError
                                ? AppColors.error
                                : AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                      onChanged: (_) {
                        if (s.error != null)
                          c.read<AuthBloc>().add(AuthClearError());
                      },
                    ),
                    if (errorText != null) ...[
                      SizedBox(height: 8.sdpSpace),
                      PText(
                        errorText,
                        level: AppFontLevel.subTitle,
                        fontColor: AppColors.error,
                        fontWeight: errorText.contains('not registered')
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ],
                    SizedBox(height: 32.sdpSpace),
                    PrimaryButton(
                      label: AppStrings.continueText,
                      loading: s.loading,
                      enabled: _valid,
                      onPressed: () => c.read<AuthBloc>().add(
                        MobileSubmitted(_ctrl.text.trim()),
                      ),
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
