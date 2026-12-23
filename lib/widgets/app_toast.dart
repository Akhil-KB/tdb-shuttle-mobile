import 'dart:async';

import 'package:flutter/material.dart';

enum AppToastTone { success, error, info }

OverlayEntry? _activeToast;

void showAppToast(
  BuildContext context,
  String message, {
  AppToastTone tone = AppToastTone.info,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;

  _activeToast?.remove();
  _activeToast = null;

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (overlayContext) {
      return _AppToastView(
        message: message,
        tone: tone,
        onDismissed: () {
          if (_activeToast == entry) {
            entry.remove();
            _activeToast = null;
          }
        },
      );
    },
  );
  _activeToast = entry;
  overlay.insert(entry);
}

class _AppToastView extends StatefulWidget {
  const _AppToastView({
    required this.message,
    required this.tone,
    required this.onDismissed,
  });

  final String message;
  final AppToastTone tone;
  final VoidCallback onDismissed;

  @override
  State<_AppToastView> createState() => _AppToastViewState();
}

class _AppToastViewState extends State<_AppToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, -0.2),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _timer = Timer(const Duration(seconds: 3), _dismiss);
  }

  Future<void> _dismiss() async {
    _timer?.cancel();
    if (!mounted) return;
    await _controller.reverse();
    widget.onDismissed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    widget.onDismissed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = switch (widget.tone) {
      AppToastTone.success => (
          background: const Color(0xFF1B6B3A),
          icon: Icons.check_circle_outline,
        ),
      AppToastTone.error => (
          background: const Color(0xFF8B1E3F),
          icon: Icons.error_outline,
        ),
      AppToastTone.info => (
          background: const Color(0xFF3E2A30),
          icon: Icons.info_outline,
        ),
    };
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight + 8;

    return Positioned(
      top: top,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _offset,
        child: FadeTransition(
          opacity: _controller,
          child: Material(
            color: colors.background,
            elevation: 6,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(14),
            child: Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Icon(colors.icon, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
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
