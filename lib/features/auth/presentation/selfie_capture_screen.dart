import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_font.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/primary_button.dart';

class SelfieCaptureScreen extends StatefulWidget {
  const SelfieCaptureScreen({super.key});
  @override
  State<SelfieCaptureScreen> createState() => _SelfieCaptureScreenState();
}

class _SelfieCaptureScreenState extends State<SelfieCaptureScreen> {
  bool _hasCamPerm = false;
  bool _checkingPerm = true;

  @override
  void initState() {
    super.initState();
    _requestCamera();
  }

  Future<void> _requestCamera() async {
    try {
      final status = await Permission.camera.request();
      if (!mounted) return;
      setState(() {
        _hasCamPerm = status.isGranted;
        _checkingPerm = false;
      });
      if (status.isPermanentlyDenied) {
        // leave fallback, user can still capture
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasCamPerm = false;
        _checkingPerm = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: const CommonAppBar(title: 'Selfie Capture'),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: Column(
        children: [
          // Capture Section - fills space between appBar and title/action
          Expanded(
            child: Container(
              margin: EdgeInsets.fromLTRB(16.sdpSpace, 16.sdpSpace, 16.sdpSpace, 0),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16.sdpRadius),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Camera preview or fallback
                  if (_checkingPerm)
                    Container(color: const Color(0xFF1A1A1A), child: const Center(child: CircularProgressIndicator(color: AppColors.primary)))
                  else if (_hasCamPerm)
                    // Live camera window simulated - use selfie bg as preview placeholder
                    Image.asset(AppAssets.imgSelfieBg, fit: BoxFit.cover)
                  else
                    // Fallback solid UI when permission denied
                    Container(
                      color: const Color(0xFF2A2A2A),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        SvgPicture.asset(AppAssets.camera, width: 48.sdpIcon, height: 48.sdpIcon, colorFilter: const ColorFilter.mode(Colors.white54, BlendMode.srcIn)),
                        SizedBox(height: 12.sdpSpace),
                        const PText('Camera permission required', level: AppFontLevel.subTitle, fontColor: Colors.white54, align: TextAlign.center),
                      ]),
                    ),
                  // Dashed ellipse overlay - on stack of current selfie being captured
                  // No solid rounded circle, only white dashed curvature
                  Center(
                    child: SizedBox(
                      width: 200.sdpSize,
                      height: 268.sdpSize,
                      child: CustomPaint(
                        painter: _DashedOvalPainter(color: Colors.white, strokeWidth: 2.5, dashLength: 10, gapLength: 8),
                      ),
                    ),
                  ),
                  // Bottom-center pill ALIGN FACE IN OVAL
                  Positioned(
                    bottom: 16.sdpSpace,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 14.sdpSpace, vertical: 7.sdpSpace),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(20.sdpRadius),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          SvgPicture.asset(AppAssets.camera, width: 14.sdpIcon, height: 14.sdpIcon, colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn)),
                          SizedBox(width: 6.sdpSpace),
                          Text('ALIGN FACE IN OVAL', style: AppFont.of(AppFontLevel.small, weight: FontWeight.w700, color: Colors.white)),
                        ]),
                      ),
                    ),
                  ),
                  // Top icons (decorative, not interactive)
                  Positioned(
                    top: 12.sdpSpace,
                    left: 12.sdpSpace,
                    child: SvgPicture.asset(AppAssets.camera, width: 20.sdpIcon, height: 20.sdpIcon, colorFilter: ColorFilter.mode(Colors.white.withValues(alpha: 0.5), BlendMode.srcIn)),
                  ),
                  Positioned(
                    top: 12.sdpSpace,
                    right: 12.sdpSpace,
                    child: Icon(Icons.cameraswitch, color: Colors.white.withValues(alpha: 0.5), size: 22.sdpIcon),
                  ),
                ],
              ),
            ),
          ),
          // Title | subtitle - just above action button, no scroll
          Padding(
            padding: EdgeInsets.fromLTRB(24.sdpSpace, 20.sdpSpace, 24.sdpSpace, 0),
            child: Column(children: [
              const PText('Biometric Validation', level: AppFontLevel.title, fontWeight: FontWeight.w700, align: TextAlign.center),
              SizedBox(height: 6.sdpSpace),
              const PText('Ensure your face is clearly lit and well-framed', level: AppFontLevel.subTitle, fontColor: AppColors.textGrey, align: TextAlign.center),
            ]),
          ),
          // Action button sticky to bottom - respects SafeArea bottom
          Padding(
            padding: EdgeInsets.fromLTRB(24.sdpSpace, 20.sdpSpace, 24.sdpSpace, 24.sdpSpace),
            child: PrimaryButton(
              label: 'Capture Selfie',
              icon: AppAssets.camera,
              onPressed: () async {
                // Capture sound + haptic
                HapticFeedback.mediumImpact();
                SystemSound.play(SystemSoundType.click);
                // Small shutter delay
                await Future.delayed(const Duration(milliseconds: 120));
                if (!context.mounted) return;
                Navigator.pop(context, true);
              },
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _DashedOvalPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;
  _DashedOvalPainter({required this.color, required this.strokeWidth, required this.dashLength, required this.gapLength});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = strokeWidth..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final path = Path()..addOval(rect);
    final dashed = Path();
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length).toDouble();
        dashed.addPath(metric.extractPath(distance, next), Offset.zero);
        distance = next + gapLength;
      }
    }
    canvas.drawPath(dashed, paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
