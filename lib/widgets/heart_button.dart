import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';

/// Bouton cœur animé : rebond élastique, petite vibration et explosion de
/// particules quand on ajoute un favori.
class HeartButton extends StatefulWidget {
  const HeartButton({
    super.key,
    required this.active,
    required this.onPressed,
    this.size = 22,
    this.filledBackground = false,
  });

  final bool active;

  /// Reçoit le centre du cœur en coordonnées globales (origine des confettis).
  final ValueChanged<Offset> onPressed;
  final double size;

  /// Fond translucide arrondi (pour poser le cœur sur une image).
  final bool filledBackground;

  @override
  State<HeartButton> createState() => _HeartButtonState();
}

class _HeartButtonState extends State<HeartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.7), weight: 15),
    TweenSequenceItem(
      tween: Tween(
        begin: 0.7,
        end: 1.35,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.35,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 55,
    ),
  ]).animate(_c);

  @override
  void didUpdateWidget(covariant HeartButton old) {
    super.didUpdateWidget(old);
    if (widget.active != old.active) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _tap() {
    HapticFeedback.lightImpact();
    final box = context.findRenderObject();
    var center = Offset.zero;
    if (box is RenderBox && box.hasSize) {
      center = box.localToGlobal(box.size.center(Offset.zero));
    }
    widget.onPressed(center);
  }

  @override
  Widget build(BuildContext context) {
    final box = widget.size + 18;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _tap,
      child: SizedBox(
        width: box,
        height: box,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (widget.filledBackground)
              Container(
                width: box,
                height: box,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.35),
                ),
              ),
            Positioned(
              left: -box * 0.45,
              top: -box * 0.45,
              width: box * 1.9,
              height: box * 1.9,
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) => CustomPaint(
                    painter: _BurstPainter(widget.active ? _c.value : 1.0),
                  ),
                ),
              ),
            ),
            ScaleTransition(
              scale: _scale,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) =>
                    FadeTransition(opacity: anim, child: child),
                child: Icon(
                  widget.active
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey(widget.active),
                  size: widget.size,
                  color: widget.active
                      ? AppColors.primary
                      : (widget.filledBackground
                            ? Colors.white
                            : Theme.of(context).colorScheme.onSurface),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final center = size.center(Offset.zero);
    final p = Curves.easeOutCubic.transform(t);
    const n = 9;
    for (var i = 0; i < n; i++) {
      final a = i * 2 * pi / n;
      final r = size.width * (0.18 + 0.30 * p);
      final pos = center + Offset(cos(a), sin(a)) * r;
      final color = i.isEven ? AppColors.primary : AppColors.accent;
      canvas.drawCircle(
        pos,
        (1 - p) * 3.2 + 0.4,
        Paint()..color = color.withValues(alpha: 1 - p),
      );
    }
    canvas.drawCircle(
      center,
      size.width * (0.12 + 0.3 * p),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * (1 - p)
        ..color = AppColors.primary.withValues(alpha: 0.6 * (1 - p)),
    );
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.t != t;
}
