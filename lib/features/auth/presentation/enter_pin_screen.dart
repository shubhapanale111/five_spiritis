import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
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
import '../../../core/utils/toast_helper.dart';
import '../../../core/widgets/exit_app_dialog.dart';
import '../../../core/widgets/primary_button.dart';
import '../bloc/auth_bloc.dart';

class EnterPinScreen extends StatefulWidget {
  const EnterPinScreen({super.key});
  @override
  State<EnterPinScreen> createState() => _EnterPinScreenState();
}

class _EnterPinScreenState extends State<EnterPinScreen> {
  final _ctrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    debugPrint('[EnterPin] accessToken: ${CacheHelper.getString(PrefKeys.authToken)}');
    // Request location permission before PIN verification
    _requestLocationPermission();
  }

  Future<void> _requestLocationPermission() async {
    try {
      final p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
        final granted = await Geolocator.requestPermission();
        debugPrint('[EnterPin] Location permission result: $granted');
      }
    } catch (e) {
      debugPrint('[EnterPin] Location permission error: $e');
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final fieldSize = ((screenW - 48 - 48) / 4).clamp(44.0, 68.0);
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
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
    );
    final focusedTheme = defaultTheme.copyWith(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 1.5),
      ),
    );

    return BlocProvider(
      create: (_) => AuthBloc(),
      // ponytail: pre-dashboard exit gate — no back button, system back asks.
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop || !context.mounted) return;
          final exit = await showExitAppDialog(context);
          if (exit && context.mounted) SystemNavigator.pop();
        },
        child: Scaffold(
          backgroundColor: AppColors.scaffold,
          body: SafeArea(
          top: false,
          bottom: Platform.isIOS ? false : true,
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (c, s) async {
              if (s.authenticated) {
                if (!c.mounted) return;
                Navigator.pushReplacementNamed(c, AppRoutes.dashboard);
              }
              if (s.error != null) {
                ToastHelper.show(c, s.error!, isError: true);
              }
            },
            builder: (c, s) => SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.sdpSpace),
              child: Column(
                children: [
                  SizedBox(height: 70.sdpSpace),
                  SvgPicture.asset(
                    AppAssets.themeLogo,
                    width: 80.sdpSize,
                    height: 80.sdpSize,
                  ),
                  SizedBox(height: 32.sdpSpace),
                  const PText(
                    AppStrings.enterPinTitle,
                    level: AppFontLevel.heading2,
                    fontWeight: FontWeight.w700,
                    align: TextAlign.center,
                  ),
                  SizedBox(height: 8.sdpSpace),
                  const PText(
                    'Enter your 4-digit PIN to access the app.',
                    level: AppFontLevel.subTitle,
                    fontColor: AppColors.textGrey,
                    align: TextAlign.center,
                  ),
                  SizedBox(height: 48.sdpSpace),
                  Pinput(
                    length: 4,
                    controller: _ctrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    obscuringWidget: Container(
                      width: fieldSize * 0.22,
                      height: fieldSize * 0.22,
                      decoration: const BoxDecoration(
                        color: AppColors.textDark,
                        shape: BoxShape.circle,
                      ),
                    ),
                    defaultPinTheme: defaultTheme,
                    focusedPinTheme: focusedTheme,
                    separatorBuilder: (_) => SizedBox(width: 16.sdpSpace),
                    onChanged: (_) {
                      if (s.error != null) c.read<AuthBloc>().add(AuthClearError());
                    },
                  ),
                  if (s.error != null) ...[
                    SizedBox(height: 12.sdpSpace),
                    PText(
                      s.error!,
                      level: AppFontLevel.small,
                      fontColor: AppColors.error,
                      align: TextAlign.center,
                    ),
                  ],
                  SizedBox(height: 48.sdpSpace),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _ctrl,
                    builder: (_, v, __) {
                      final enabled = v.text.trim().length == 4 && !s.loading;
                      return PrimaryButton(
                        label: AppStrings.continueText,
                        loading: s.loading,
                        enabled: enabled,
                        onPressed: enabled
                            ? () => c.read<AuthBloc>().add(
                                PinEntered(v.text.trim()),
                              )
                            : null,
                      );
                    },
                  ),
                  SizedBox(height: 24.sdpSpace),
                  const PText(
                    'Forgot PIN?-Contact Admin',
                    level: AppFontLevel.subTitle,
                    fontColor: AppColors.textGrey,
                    align: TextAlign.center,
                  ),
                  SizedBox(height: 24.sdpSpace),
                ],
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}
