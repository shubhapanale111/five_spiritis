import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'p_text.dart';
import 'sdp.dart';

/// Single toast helper: error = red + alert icon, normal = dark + dot.
/// Toasts slide in at the TOP of the screen and auto-dismiss after 2.5s.
class ToastHelper {
  ToastHelper._();

  static OverlayEntry? _current;

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    dismiss();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _TopToast(
        message: message,
        isError: isError,
        onFinished: () {
          if (identical(_current, entry)) {
            _current = null;
            entry.remove();
          }
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  /// Hides the toast currently on screen, if any (safe to call anytime).
  static void dismiss() {
    final entry = _current;
    _current = null;
    entry?.remove();
  }
}

class _TopToast extends StatefulWidget {
  final String message;
  final bool isError;
  final VoidCallback onFinished;

  const _TopToast({
    required this.message,
    required this.isError,
    required this.onFinished,
  });

  @override
  State<_TopToast> createState() => _TopToastState();
}

class _TopToastState extends State<_TopToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );
  late final Animation<Offset> _slide = Tween(
    begin: const Offset(0, -1),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
  late final Animation<double> _fade = CurvedAnimation(
    parent: _ctrl,
    curve: Curves.easeOut,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ctrl.forward();
    _timer = Timer(const Duration(milliseconds: 2500), _exit);
  }

  void _exit() {
    _timer?.cancel();
    _ctrl.reverse().whenComplete(widget.onFinished);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Positioned(
      top: topInset + 12.sdpSpace,
      left: 16.sdpSpace,
      right: 16.sdpSpace,
      child: IgnorePointer(
        child: SlideTransition(
          position: _slide,
          child: FadeTransition(
            opacity: _fade,
            child: Material(
              color: widget.isError ? AppColors.error : AppColors.textDark,
              borderRadius: BorderRadius.circular(16.sdpRadius),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.sdpSpace,
                  vertical: 12.sdpSpace,
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.isError ? Icons.error_outline : Icons.circle,
                      size: widget.isError ? 20 : 10,
                      color: Colors.white,
                    ),
                    SizedBox(width: 10.sdpSpace),
                    Expanded(
                      child: PText.title(
                        widget.message,
                        fontColor: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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