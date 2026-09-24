import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../utils/sdp.dart';

/// Wraps skeleton placeholders in a repeating shimmer sweep.
class SkeletonShimmer extends StatefulWidget {
  final Widget child;

  const SkeletonShimmer({super.key, required this.child});

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => ShaderMask(
        // srcATop: the shimmer gradient only paints over the skeleton boxes,
        // leaving transparent areas untouched.
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) {
          // A gradient rect wider than the content slides across it, sweeping
          // the highlight band; areas outside the rect clamp to the base color.
          final width = bounds.width + 600;
          final dx = -600 + (width) * _controller.value;
          return const LinearGradient(
            colors: [
              AppColors.skeletonBase,
              AppColors.skeletonHighlight,
              AppColors.skeletonBase,
            ],
            stops: [0.45, 0.5, 0.55],
          ).createShader(Rect.fromLTWH(dx, 0, width, bounds.height));
        },
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Rounded placeholder block.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height.sdpSize,
      decoration: BoxDecoration(
        color: AppColors.skeletonBase,
        borderRadius: BorderRadius.circular(radius.sdpRadius),
      ),
    );
  }
}

/// Round placeholder (avatars, icon buttons).
class SkeletonCircle extends StatelessWidget {
  final double size;

  const SkeletonCircle({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.sdpSize,
      height: size.sdpSize,
      decoration: const BoxDecoration(
        color: AppColors.skeletonBase,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Two rows of three stat cells — matches the stats grids on both tabs.
class SkeletonStatsGrid extends StatelessWidget {
  const SkeletonStatsGrid({super.key});

  Widget _cell() =>
      const Expanded(child: SkeletonBox(height: 64, radius: 12));

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _cell(),
            SizedBox(width: 8.sdpSpace),
            _cell(),
            SizedBox(width: 8.sdpSpace),
            _cell(),
          ],
        ),
        SizedBox(height: 8.sdpSpace),
        Row(
          children: [
            _cell(),
            SizedBox(width: 8.sdpSpace),
            _cell(),
            SizedBox(width: 8.sdpSpace),
            _cell(),
          ],
        ),
      ],
    );
  }
}

/// Generic white list card skeleton: thumbnail + text lines + footer row.
class SkeletonListCard extends StatelessWidget {
  final double thumbSize;

  const SkeletonListCard({super.key, this.thumbSize = 72});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.sdpSpace),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.sdpRadius),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: thumbSize, height: thumbSize, radius: 10),
              SizedBox(width: 12.sdpSpace),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SkeletonBox(height: 16, radius: 6),
                    SizedBox(height: 8.sdpSpace),
                    const SkeletonBox(width: 140, height: 12, radius: 6),
                    SizedBox(height: 6.sdpSpace),
                    const SkeletonBox(width: 100, height: 12, radius: 6),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.sdpSpace),
            child: const Divider(height: 1, color: AppColors.borderLight),
          ),
          Row(
            children: [
              const SkeletonBox(width: 80, height: 14, radius: 6),
              SizedBox(width: 12.sdpSpace),
              const SkeletonBox(width: 80, height: 14, radius: 6),
              const Spacer(),
              const SkeletonBox(width: 56, height: 14, radius: 6),
            ],
          ),
        ],
      ),
    );
  }
}
