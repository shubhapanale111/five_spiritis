import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../utils/sdp.dart';

/// Figma LoadingIndicator — circular 32, stroke 3, #C99D7B.
class AppLoadingIndicator extends StatelessWidget {
  final double size;
  final double strokeWidth;
  final Color color;

  const AppLoadingIndicator({
    super.key,
    this.size = 32,
    this.strokeWidth = 3,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size.sdpSize,
        height: size.sdpSize,
        child: CircularProgressIndicator(
          strokeWidth: strokeWidth,
          color: color,
        ),
      ),
    );
  }
}
