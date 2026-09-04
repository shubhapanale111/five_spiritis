import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/primary_button.dart';

class ScanBarcodeScreen extends StatefulWidget {
  const ScanBarcodeScreen({super.key});

  @override
  State<ScanBarcodeScreen> createState() => _ScanBarcodeScreenState();
}

class _ScanBarcodeScreenState extends State<ScanBarcodeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  MobileScannerController? _controller;
  bool _flashOn = false;
  bool _disposed = false;

  bool _checkingPerm = true;
  bool _hasCamPerm = false;
  bool _camInitialized = false;

  late final AnimationController _lineController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lineController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposed = true;
    _lineController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _controller;
    if (c == null) return;
    if (state == AppLifecycleState.inactive) {
      c.dispose();
      _camInitialized = false;
    } else if (state == AppLifecycleState.resumed && _hasCamPerm) {
      _initCamera();
    }
  }

  Future<void> _requestCamera() async {
    setState(() => _checkingPerm = true);
    try {
      var status = await Permission.camera.status;
      if (!status.isGranted) status = await Permission.camera.request();
      if (!mounted) return;
      final granted = status.isGranted;
      setState(() {
        _hasCamPerm = granted;
        _checkingPerm = false;
      });
      if (granted) {
        await _initCamera();
      } else {
        await _disposeCamera();
        if (status.isPermanentlyDenied) await openAppSettings();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasCamPerm = false;
        _checkingPerm = false;
      });
    }
  }

  Future<void> _initCamera() async {
    try {
      final controller = MobileScannerController(torchEnabled: false, facing: CameraFacing.back);
      if (!mounted) { await controller.dispose(); return; }
      await _controller?.dispose();
      setState(() {
        _controller = controller;
        _camInitialized = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _camInitialized = false);
    }
  }

  Future<void> _disposeCamera() async {
    try { await _controller?.dispose(); } catch (_) {}
    _controller = null;
    _camInitialized = false;
  }

  void _onDetect(BarcodeCapture capture) {
    if (_disposed) return;
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code != null && code.isNotEmpty) Navigator.pop(context, code);
  }

  void _toggleFlash() {
    if (_controller == null || !_hasCamPerm) return;
    _flashOn = !_flashOn;
    _controller?.toggleTorch();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bool showLive = _hasCamPerm && !_checkingPerm && _camInitialized && _controller != null;
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: const CommonAppBar(title: AppStrings.scanBarcode),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 20.sdpSpace),
        child: Column(
          children: [
            if (_checkingPerm)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace, vertical: 40.sdpSpace),
                child: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
              )
            else if (showLive)
              _scannerCardLive()
            else
              _permissionCard(),
            if (showLive) ...[
              SizedBox(height: 20.sdpSpace),
              _flashButton(),
            ],
            SizedBox(height: 40.sdpSpace),
          ],
        ),
      ),
    );
  }

  // Live card: Stack -> Column{ Card{ Scan Area rectangular + title/subtitle } }
  Widget _scannerCardLive() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
      padding: EdgeInsets.all(16.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          _scanArea(),
          SizedBox(height: 16.sdpSpace),
          const PText.title(AppStrings.scanBarcode, fontWeight: FontWeight.w700, fontColor: AppColors.textDark),
          SizedBox(height: 8.sdpSpace),
          const PText.medium(AppStrings.scanFrameHint, fontColor: AppColors.textGrey, align: TextAlign.center),
        ],
      ),
    );
  }

  Widget _scanArea() {
    // Rectangular scan area — square-ish with rounded corners 24 per image
    return ClipRRect(
      borderRadius: BorderRadius.circular(24.sdpRadius),
      child: Container(
        width: double.infinity,
        height: 360.sdpSize,
        color: Colors.grey[200],
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Live back camera
            Positioned.fill(child: MobileScanner(controller: _controller!, onDetect: _onDetect)),
            // Outer golden clips layer (most adjacent corner with padding)
            _outerGoldenLayer(),
            // Animated red line within outer golden boundary
            AnimatedBuilder(
              animation: _lineController,
              builder: (_, __) {
                return Positioned(
                  top: 14.sdpSpace + _lineController.value * (360.sdpSize - 28.sdpSpace - 2),
                  left: 14.sdpSpace,
                  right: 14.sdpSpace,
                  child: Container(height: 2.sdpSize, color: AppColors.error),
                );
              },
            ),
            // Centered white clips + dot
            _centerWhiteLayer(),
          ],
        ),
      ),
    );
  }

  Widget _outerGoldenLayer() {
    const inset = 12.0;
    return Stack(
      children: [
        Positioned(top: inset, left: inset, child: _goldenL(top: true, left: true)),
        Positioned(top: inset, right: inset, child: _goldenL(top: true, left: false)),
        Positioned(bottom: inset, left: inset, child: _goldenL(top: false, left: true)),
        Positioned(bottom: inset, right: inset, child: _goldenL(top: false, left: false)),
      ],
    );
  }

  Widget _goldenL({required bool top, required bool left}) {
    // double line effect: white shadow offset 2 behind golden
    return SizedBox(
      width: 32.sdpSize,
      height: 32.sdpSize,
      child: Stack(
        children: [
          Positioned(
            top: top ? 2 : 0,
            left: left ? 2 : 0,
            right: left ? 0 : 2,
            bottom: top ? 0 : 2,
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: top ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
                  left: left ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
                  right: !left ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
                  bottom: !top ? const BorderSide(color: Colors.white, width: 3) : BorderSide.none,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: top ? const BorderSide(color: AppColors.primary, width: 3) : BorderSide.none,
                  left: left ? const BorderSide(color: AppColors.primary, width: 3) : BorderSide.none,
                  right: !left ? const BorderSide(color: AppColors.primary, width: 3) : BorderSide.none,
                  bottom: !top ? const BorderSide(color: AppColors.primary, width: 3) : BorderSide.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _centerWhiteLayer() {
    return Center(
      child: SizedBox(
        width: 120.sdpSize,
        height: 120.sdpSize,
        child: Stack(
          children: [
            Positioned(top: 0, left: 0, child: _whiteL(top: true, left: true)),
            Positioned(top: 0, right: 0, child: _whiteL(top: true, left: false)),
            Positioned(bottom: 0, left: 0, child: _whiteL(top: false, left: true)),
            Positioned(bottom: 0, right: 0, child: _whiteL(top: false, left: false)),
            Center(
              child: Container(
                width: 6.sdpSize,
                height: 6.sdpSize,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 4)]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _whiteL({required bool top, required bool left}) {
    return Container(
      width: 28.sdpSize,
      height: 28.sdpSize,
      decoration: BoxDecoration(
        border: Border(
          top: top ? const BorderSide(color: Colors.white, width: 2.5) : BorderSide.none,
          left: left ? const BorderSide(color: Colors.white, width: 2.5) : BorderSide.none,
          right: !left ? const BorderSide(color: Colors.white, width: 2.5) : BorderSide.none,
          bottom: !top ? const BorderSide(color: Colors.white, width: 2.5) : BorderSide.none,
        ),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 2)],
      ),
    );
  }

  Widget _permissionCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
      padding: EdgeInsets.fromLTRB(16.sdpSpace, 28.sdpSpace, 16.sdpSpace, 24.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(AppAssets.camera, width: 60.sdpIcon, height: 60.sdpIcon),
          SizedBox(height: 12.sdpSpace),
          const PText.title('Camera Permission Needed', fontWeight: FontWeight.w700, fontColor: AppColors.textDark, align: TextAlign.center),
          SizedBox(height: 8.sdpSpace),
          const PText.medium('To scan the product we need access for the camera to detect the barcode', fontColor: AppColors.textGrey, align: TextAlign.center),
          SizedBox(height: 20.sdpSpace),
          SizedBox(
            width: 160.sdpSize,
            height: 44.sdpSize,
            child: PrimaryButton(label: AppStrings.allowAccess, onPressed: _requestCamera),
          ),
        ],
      ),
    );
  }

  Widget _flashButton() {
    return GestureDetector(
      onTap: _toggleFlash,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.sdpSpace, vertical: 10.sdpSpace),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(24.sdpRadius)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          SvgPicture.asset(AppAssets.flash, width: 18.sdpIcon, height: 18.sdpIcon, colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn)),
          SizedBox(width: 6.sdpSpace),
          const PText.subTitle(AppStrings.toggleFlash, fontWeight: FontWeight.w600, fontColor: AppColors.textDark),
        ]),
      ),
    );
  }
}
