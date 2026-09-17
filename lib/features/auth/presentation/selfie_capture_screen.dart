import 'dart:async';
import 'dart:io' show Platform;

import 'package:audioplayers/audioplayers.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/primary_button.dart';

class SelfieCaptureScreen extends StatefulWidget {
  const SelfieCaptureScreen({super.key});

  @override
  State<SelfieCaptureScreen> createState() => _SelfieCaptureScreenState();
}

class _SelfieCaptureScreenState extends State<SelfieCaptureScreen> with WidgetsBindingObserver {
  bool _hasCamPerm = false;
  bool _checkingPerm = true;
  bool _isAligned = false;

  CameraController? _controller;
  bool _camInitialized = false;
  // ignore: unused_field
  String? _capturedPath; // ponytail: cache till app kill for demo, kept in memory
  final AudioPlayer _shutter = AudioPlayer();
  FaceDetector? _faceDetector;
  bool _isProcessing = false;
  DateTime _lastProcessed = DateTime.fromMillisecondsSinceEpoch(0);
  bool _flash = false;
  Completer<void>? _shutterDone;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableContours: false,
        enableLandmarks: false,
        enableClassification: false,
        performanceMode: FaceDetectorMode.fast,
      ),
    );
    _shutter.onPlayerComplete.listen((_) => _shutterDone?.complete());
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopStream();
    _controller?.dispose();
    _faceDetector?.close();
    _shutter.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _stopStream();
      c.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _requestCamera() async {
    setState(() => _checkingPerm = true);
    try {
      var status = await Permission.camera.status;
      if (!status.isGranted) {
        status = await Permission.camera.request();
      }
      if (!mounted) return;
      final granted = status.isGranted;
      setState(() {
        _hasCamPerm = granted;
        _checkingPerm = false;
      });
      if (granted) {
        await _initCamera();
        if (!mounted) return;
        setState(() => _isAligned = false);
      } else {
        setState(() => _isAligned = false);
        await _disposeCamera();
      }
      if (status.isPermanentlyDenied) {
        await openAppSettings();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasCamPerm = false;
        _checkingPerm = false;
        _isAligned = false;
      });
    }
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(front, ResolutionPreset.medium, enableAudio: false);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      await _controller?.dispose();
      setState(() {
        _controller = controller;
        _camInitialized = true;
      });
      await _startStream();
    } catch (_) {
      if (!mounted) return;
      setState(() => _camInitialized = false);
    }
  }

  Future<void> _disposeCamera() async {
    await _stopStream();
    try {
      await _controller?.dispose();
    } catch (_) {}
    _controller = null;
    _camInitialized = false;
  }

  Future<void> _startStream() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.isStreamingImages) return;
    try {
      await c.startImageStream(_onImage);
    } catch (_) {}
  }

  Future<void> _stopStream() async {
    final c = _controller;
    if (c == null || !c.value.isStreamingImages) return;
    try {
      await c.stopImageStream();
    } catch (_) {}
  }

  Future<void> _onImage(CameraImage image) async {
    if (_isProcessing) return;
    final now = DateTime.now();
    if (now.difference(_lastProcessed).inMilliseconds < 300) return;
    _isProcessing = true;
    _lastProcessed = now;
    try {
      final inputImage = _inputImageFromCameraImage(image);
      if (inputImage == null) {
        _isProcessing = false;
        return;
      }
      final faces = await _faceDetector!.processImage(inputImage);
      if (!mounted) {
        _isProcessing = false;
        return;
      }
      final aligned = _isFaceAligned(faces, Size(image.width.toDouble(), image.height.toDouble()));
      // debug: log to verify detector is working
      // ignore: avoid_print
      print('MLKit faces:${faces.length} aligned:$aligned box:${faces.isNotEmpty ? faces.first.boundingBox : null}');
      if (mounted && aligned != _isAligned) {
        setState(() => _isAligned = aligned);
      } else if (mounted && faces.isEmpty && _isAligned) {
        setState(() => _isAligned = false);
      }
    } catch (e) {
      // ignore: avoid_print
      print('MLKit error: $e');
    } finally {
      _isProcessing = false;
    }
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    final camera = _controller?.description;
    if (camera == null) return null;
    final rotation = InputImageRotationValue.fromRawValue(camera.sensorOrientation) ?? InputImageRotation.rotation0deg;
    final format = InputImageFormatValue.fromRawValue(image.format.raw) ?? InputImageFormat.nv21;
    if (format != InputImageFormat.nv21 && format != InputImageFormat.yuv420 && format != InputImageFormat.yuv_420_888 && format != InputImageFormat.bgra8888) {
      return null;
    }
    // Proper YUV420 -> NV21 conversion for Android
    if (image.planes.length == 3 && (format == InputImageFormat.yuv420 || format == InputImageFormat.yuv_420_888)) {
      final bytes = _convertYUV420ToNV21(image);
      if (bytes == null) return null;
      final size = Size(image.width.toDouble(), image.height.toDouble());
      return InputImage.fromBytes(bytes: bytes, metadata: InputImageMetadata(size: size, rotation: rotation, format: InputImageFormat.nv21, bytesPerRow: image.width));
    }
    if (image.planes.length != 1) {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();
      final size = Size(image.width.toDouble(), image.height.toDouble());
      return InputImage.fromBytes(bytes: bytes, metadata: InputImageMetadata(size: size, rotation: rotation, format: format, bytesPerRow: image.planes[0].bytesPerRow));
    }
    final bytes = image.planes[0].bytes;
    final size = Size(image.width.toDouble(), image.height.toDouble());
    return InputImage.fromBytes(bytes: bytes, metadata: InputImageMetadata(size: size, rotation: rotation, format: format, bytesPerRow: image.planes[0].bytesPerRow));
  }

  Uint8List? _convertYUV420ToNV21(CameraImage image) {
    try {
      final width = image.width;
      final height = image.height;
      final yPlane = image.planes[0];
      final uPlane = image.planes[1];
      final vPlane = image.planes[2];
      final yBuffer = yPlane.bytes;
      final uBuffer = uPlane.bytes;
      final vBuffer = vPlane.bytes;
      final numPixels = width * height;
      final nv21 = Uint8List(numPixels + (numPixels ~/ 2));
      int idY = 0;
      int idUV = numPixels;
      final yRowStride = yPlane.bytesPerRow;
      final uvRowStride = uPlane.bytesPerRow;
      final uvPixelStride = uPlane.bytesPerPixel ?? 1;
      for (int y = 0; y < height; y++) {
        final yOffset = y * yRowStride;
        final rowLength = width;
        if (yOffset + rowLength <= yBuffer.length) {
          nv21.setRange(idY, idY + rowLength, yBuffer, yOffset);
          idY += width;
        }
      }
      // UV interleaved VU for NV21
      for (int y = 0; y < height ~/ 2; y++) {
        final uvOffset = y * uvRowStride;
        for (int x = 0; x < width ~/ 2; x++) {
          final uvIndex = uvOffset + x * uvPixelStride;
          if (uvIndex < vBuffer.length && uvIndex < uBuffer.length) {
            nv21[idUV++] = vBuffer[uvIndex];
            nv21[idUV++] = uBuffer[uvIndex];
          }
        }
      }
      return nv21;
    } catch (_) {
      return null;
    }
  }

  bool _isFaceAligned(List<Face> faces, Size imageSize) {
    if (faces.isEmpty) return false;
    final face = faces.first;
    final box = face.boundingBox;
    // ponytail: relaxed 0.35 center, 0.15 size — tighten if green too permissive
    final faceCenter = box.center;
    final imageCenter = Offset(imageSize.width / 2, imageSize.height / 2);
    final dx = (faceCenter.dx - imageCenter.dx).abs();
    final dy = (faceCenter.dy - imageCenter.dy).abs();
    final centered = dx < imageSize.width * 0.35 && dy < imageSize.height * 0.35;
    final largeEnough = box.width > imageSize.width * 0.15 && box.height > imageSize.height * 0.15;
    // For debug: any face = green is most permissive; use centered && largeEnough for oval fidelity
    // To verify detector works, uncomment: return true;
    return centered && largeEnough;
  }

  // ponytail: private asset, muted on error, never blocks the capture flow.
  Future<void> _playShutter() async {
    final done = _shutterDone ??= Completer<void>();
    try {
      await _shutter.stop();
      await _shutter.play(AssetSource('sounds/shutter.mp3'));
    } catch (_) {
      done.complete();
    }
    await done.future.timeout(const Duration(seconds: 2), onTimeout: () {});
    _shutterDone = null;
  }

  void _triggerFlash() {
    setState(() => _flash = true);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => _flash = false);
    });
  }

  Future<void> _capture() async {
    if (!_hasCamPerm || _controller == null || !_controller!.value.isInitialized) return;
    if (!_isAligned) return;
    try {
      await _stopStream();
      final file = await _controller!.takePicture();
      _capturedPath = file.path;
      HapticFeedback.mediumImpact();
      _triggerFlash();
      await _playShutter();
      if (!mounted) return;
      Navigator.pop(context, _capturedPath);
    } catch (_) {
      HapticFeedback.mediumImpact();
      _triggerFlash();
      await _playShutter();
      if (!mounted) return;
      Navigator.pop(context, _capturedPath);
    } finally {
      // restart stream if still on page (user cancelled)
      if (mounted && _hasCamPerm) {
        try {
          await _startStream();
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool showOval = _hasCamPerm && !_checkingPerm;
    final bool showPreview = _hasCamPerm && _camInitialized && _controller != null && _controller!.value.isInitialized;
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: Column(
          children: [
            const CommonAppBar(title: AppStrings.selfieCaptureTitle, showBack: true),
            Expanded(
              child: Container(
                margin: EdgeInsets.fromLTRB(16.sdpSpace, 16.sdpSpace, 16.sdpSpace, 0),
                decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(16.sdpRadius)),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_checkingPerm)
                      Container(color: const Color(0xFF1A1A1A), child: const Center(child: CircularProgressIndicator(color: AppColors.primary)))
                    else if (_hasCamPerm)
                      showPreview
                          ? CameraPreview(_controller!)
                          : Container(color: const Color(0xFF1A1A1A), child: const Center(child: CircularProgressIndicator(color: AppColors.primary)))
                    else
                      Container(
                        color: const Color(0xFF2A2A2A),
                        child: Center(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            SvgPicture.asset(AppAssets.camera, width: 60.sdpIcon, height: 60.sdpIcon),
                            SizedBox(height: 12.sdpSpace),
                            const PText.subTitle(AppStrings.cameraPermissionRequired, fontWeight: FontWeight.w700, fontColor: Colors.white, align: TextAlign.center),
                            SizedBox(height: 16.sdpSpace),
                            SizedBox(
                              width: 160.sdpSize,
                              height: 40.sdpSize,
                              child: ElevatedButton(
                                onPressed: _requestCamera,
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.sdpRadius))),
                                child: const PText.small(AppStrings.allowAccess, fontWeight: FontWeight.w700, fontColor: Colors.white, align: TextAlign.center),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    if (showOval)
                      Center(
                        child: SizedBox(
                          width: 250.sdpSize,
                          height: 332.sdpSize,
                          child: CustomPaint(painter: _DashedOvalPainter(color: _isAligned ? const Color(0xFF22C55E) : const Color(0xFFEF4444), strokeWidth: 2.5, dashLength: 10, gapLength: 8)),
                        ),
                      ),
                    if (showOval)
                      Positioned(
                        bottom: 16.sdpSpace,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 14.sdpSpace, vertical: 7.sdpSpace),
                            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(20.sdpRadius)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              SvgPicture.asset(AppAssets.cameraLensFace, width: 14.sdpIcon, height: 14.sdpIcon),
                              SizedBox(width: 6.sdpSpace),
                              const PText.small(AppStrings.alignFaceOval, fontWeight: FontWeight.w700, fontColor: Colors.white),
                            ]),
                          ),
                        ),
                      ),
                    if (_flash)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedOpacity(
                            opacity: _flash ? 0.9 : 0,
                            duration: const Duration(milliseconds: 160),
                            child: const ColoredBox(color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.sdpSpace, 20.sdpSpace, 24.sdpSpace, 0),
              child: Column(children: [
                const PText.title(AppStrings.biometricValidation, fontWeight: FontWeight.w700, align: TextAlign.center),
                SizedBox(height: 6.sdpSpace),
                const PText.subTitle(AppStrings.ensureFaceLit, fontColor: AppColors.textGrey, align: TextAlign.center),
              ]),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.sdpSpace, 20.sdpSpace, 24.sdpSpace, 24.sdpSpace),
              child: PrimaryButton(label: AppStrings.captureSelfie, icon: AppAssets.cameraClick, iconLeading: true, enabled: _isAligned, onPressed: _capture),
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
