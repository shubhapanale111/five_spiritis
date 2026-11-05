import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'nfc_theme.dart';

/// The hero illustration of a phone tapping an NFC tag with radiating radio waves.
class NfcTapIllustration extends StatefulWidget {
  final double height;
  final bool showNfcText;
  final bool isScanning;

  const NfcTapIllustration({
    super.key,
    this.height = 140,
    this.showNfcText = true,
    this.isScanning = false,
  });

  @override
  State<NfcTapIllustration> createState() => _NfcTapIllustrationState();
}

class _NfcTapIllustrationState extends State<NfcTapIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        return CustomPaint(
          size: Size(widget.height * 1.5, widget.height),
          painter: _NfcTapPainter(
            showNfcText: widget.showNfcText,
            isScanning: widget.isScanning,
            animValue: _anim.value,
          ),
        );
      },
    );
  }
}

class _NfcTapPainter extends CustomPainter {
  final bool showNfcText;
  final bool isScanning;
  final double animValue;

  _NfcTapPainter({
    required this.showNfcText,
    required this.isScanning,
    required this.animValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // 1. Soft background blob
    final blobPaint = Paint()
      ..color = const Color(0xFFF7EFE7).withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    final blobRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx + 10, cy),
        width: size.width * 0.85,
        height: size.height * 0.9,
      ),
      const Radius.circular(32),
    );
    canvas.drawRRect(blobRRect, blobPaint);

    // 2. NFC Card (rounded square behind or to the right of the phone)
    final cardCenter = Offset(cx + size.width * 0.22, cy - size.height * 0.08);
    final cardSize = size.height * 0.46;

    final cardBgPaint = Paint()
      ..color = const Color(0xFFF7E8D8)
      ..style = PaintingStyle.fill;
    final cardBorderPaint = Paint()
      ..color = const Color(0xFF915C38)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final cardRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: cardCenter,
        width: cardSize,
        height: cardSize,
      ),
      const Radius.circular(14),
    );
    canvas.drawRRect(cardRect, cardBgPaint);
    canvas.drawRRect(cardRect, cardBorderPaint);

    // 3. Radiating waves from card (3 arcs)
    final wavePaint = Paint()
      ..color = const Color(0xFF915C38)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final waveCenter = Offset(cardCenter.dx + cardSize * 0.2, cardCenter.dy);
    for (int i = 0; i < 3; i++) {
      final baseRadius = cardSize * 0.45 + (i * cardSize * 0.22);
      final pulseRadius = isScanning
          ? baseRadius + 4 * math.sin((animValue * math.pi * 2) + (i * 0.8))
          : baseRadius;

      final waveRect = Rect.fromCircle(
        center: waveCenter,
        radius: pulseRadius,
      );

      // Draw arc on the right
      canvas.drawArc(
        waveRect,
        -math.pi / 4.2,
        math.pi / 2.1,
        false,
        wavePaint,
      );
    }

    // 4. Phone (Tilted at -18 degrees)
    canvas.save();
    final phoneCenter = Offset(cx - size.width * 0.12, cy + size.height * 0.05);
    canvas.translate(phoneCenter.dx, phoneCenter.dy);
    canvas.rotate(-18 * math.pi / 180);

    final phoneW = size.height * 0.48;
    final phoneH = size.height * 0.84;

    final phoneBg = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final phoneBorder = Paint()
      ..color = const Color(0xFF231C18)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;

    final phoneRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: phoneW, height: phoneH),
      const Radius.circular(14),
    );
    canvas.drawRRect(phoneRRect, phoneBg);
    canvas.drawRRect(phoneRRect, phoneBorder);

    // Screen content
    if (showNfcText) {
      final textSpan = TextSpan(
        text: 'NFC',
        style: TextStyle(
          color: const Color(0xFF915C38),
          fontSize: size.height * 0.14,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );
    } else {
      // Draw wave icon ~
      final waveIconPaint = Paint()
        ..color = const Color(0xFF915C38)
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final p = Path();
      p.moveTo(-phoneW * 0.25, 0);
      p.quadraticBezierTo(-phoneW * 0.12, -phoneH * 0.08, 0, 0);
      p.quadraticBezierTo(phoneW * 0.12, phoneH * 0.08, phoneW * 0.25, 0);
      canvas.drawPath(p, waveIconPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NfcTapPainter oldDelegate) {
    return oldDelegate.isScanning != isScanning ||
        oldDelegate.showNfcText != showNfcText ||
        oldDelegate.animValue != animValue;
  }
}

/// The Erase illustration: soft warm halo with a centered red trash icon.
class NfcEraseIllustration extends StatelessWidget {
  final double size;
  const NfcEraseIllustration({super.key, this.size = 90});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 40,
      height: size + 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer subtle aura
          Container(
            width: size + 36,
            height: size + 36,
            decoration: BoxDecoration(
              color: const Color(0xFFFBECE8).withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
          ),
          // Inner peach container
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: const Color(0xFFF9E4DE),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Center(
              child: Icon(
                Icons.delete_outline_rounded,
                color: NfcTheme.danger,
                size: 42,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

