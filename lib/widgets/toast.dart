import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';

enum ToastType { success, warning, error, info }

/// Toasts modernes : entrée/sortie animées, icône animée, barre de progression,
/// couleur selon le type, swipe vers le haut pour fermer.
///
/// Usage : `AppToast.show(context, ToastType.success, '🎉 Billet réservé avec succès');`
class AppToast {
  AppToast._();

  static OverlayEntry? _current;
  static Timer? _guard;

  static void show(
    BuildContext context,
    ToastType type,
    String title, {
    String? message,
    Duration duration = const Duration(milliseconds: 3200),
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _dismissNow();

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastView(
        type: type,
        title: title,
        message: message,
        duration: duration,
        onClosed: () {
          if (_current == entry) _current = null;
          if (entry.mounted) entry.remove();
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
    HapticFeedback.selectionClick();
  }

  static void _dismissNow() {
    _guard?.cancel();
    final e = _current;
    _current = null;
    if (e != null && e.mounted) e.remove();
  }
}

class _ToastView extends StatefulWidget {
  const _ToastView({
    required this.type,
    required this.title,
    required this.duration,
    required this.onClosed,
    this.message,
  });

  final ToastType type;
  final String title;
  final String? message;
  final Duration duration;
  final VoidCallback onClosed;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView> with TickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    reverseDuration: const Duration(milliseconds: 280),
  );
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  bool _closing = false;
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    _in.forward();
    _progress.forward().whenComplete(_close);
  }

  Future<void> _close() async {
    if (_closing || !mounted) return;
    _closing = true;
    _progress.stop();
    await _in.reverse();
    if (mounted) widget.onClosed();
  }

  @override
  void dispose() {
    _in.dispose();
    _progress.dispose();
    super.dispose();
  }

  (Color, IconData) get _style => switch (widget.type) {
    ToastType.success => (AppColors.success, Icons.check_circle_rounded),
    ToastType.warning => (AppColors.secondary, Icons.bolt_rounded),
    ToastType.error => (AppColors.primary, Icons.error_rounded),
    ToastType.info => (AppColors.info, Icons.confirmation_number_rounded),
  };

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _style;
    final top = MediaQuery.of(context).padding.top + 10;

    final slide = CurvedAnimation(
      parent: _in,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );

    return Positioned(
      top: top,
      left: 16,
      right: 16,
      child: AnimatedBuilder(
        animation: slide,
        builder: (context, child) {
          return Opacity(
            opacity: _in.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, -90 * (1 - slide.value) + _drag),
              child: Transform.scale(
                scale: 0.92 + 0.08 * slide.value.clamp(0.0, 1.2),
                child: child,
              ),
            ),
          );
        },
        child: GestureDetector(
          onTap: _close,
          onVerticalDragUpdate: (d) {
            setState(() => _drag = (_drag + d.delta.dy).clamp(-120.0, 12.0));
          },
          onVerticalDragEnd: (d) {
            if (_drag < -30 || (d.primaryVelocity ?? 0) < -300) {
              _close();
            } else {
              setState(() => _drag = 0);
            }
          },
          child: Material(
            color: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                color: context.ev.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: color.withValues(alpha: 0.45)),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Row(
                      children: [
                        _AnimatedToastIcon(icon: icon, color: color),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.title,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (widget.message != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  widget.message!,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: context.ev.muted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _progress,
                    builder: (context, _) => LinearProgressIndicator(
                      value: 1 - _progress.value,
                      minHeight: 3,
                      color: color,
                      backgroundColor: color.withValues(alpha: 0.12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedToastIcon extends StatelessWidget {
  const _AnimatedToastIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.scale(
        scale: t,
        child: Transform.rotate(angle: (1 - t) * -0.8, child: child),
      ),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}
