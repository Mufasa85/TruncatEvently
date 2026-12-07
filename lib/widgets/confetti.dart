import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';

/// Effets de célébration (confettis, étoiles, particules) affichés dans
/// l'Overlay racine, par-dessus toute l'app, sans bloquer les interactions.
class Celebrate {
  Celebrate._();

  static void confetti(
    BuildContext context, {
    Offset? origin,
    bool big = false,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: _ConfettiLayer(
          origin: origin,
          big: big,
          onDone: () {
            if (entry.mounted) entry.remove();
          },
        ),
      ),
    );
    overlay.insert(entry);
    HapticFeedback.mediumImpact();
  }
}

enum _Shape { rect, circle, star, ribbon }

class _Particle {
  _Particle({
    required this.pos,
    required this.vel,
    required this.color,
    required this.size,
    required this.shape,
    required this.spin,
    required this.phase,
  });

  final Offset pos;
  final Offset vel;
  final Color color;
  final double size;
  final _Shape shape;
  final double spin;
  final double phase;
}

class _ConfettiLayer extends StatefulWidget {
  const _ConfettiLayer({this.origin, required this.big, required this.onDone});

  final Offset? origin;
  final bool big;
  final VoidCallback onDone;

  @override
  State<_ConfettiLayer> createState() => _ConfettiLayerState();
}

class _ConfettiLayerState extends State<_ConfettiLayer>
    with SingleTickerProviderStateMixin {
  static const _palette = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.accent,
    Color(0xFFFFFFFF),
    Color(0xFFFB7185),
  ];

  late final AnimationController _c;
  List<_Particle>? _particles;
  late final Duration _total = Duration(milliseconds: widget.big ? 3200 : 2200);

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: _total)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) widget.onDone();
      })
      ..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  List<_Particle> _build(Size size) {
    final rnd = Random();
    final origin = widget.origin ?? Offset(size.width / 2, size.height * 0.38);
    final count = widget.big ? 140 : 46;
    final speed = widget.big ? 900.0 : 520.0;
    return List.generate(count, (i) {
      final angle = rnd.nextDouble() * 2 * pi;
      final v = speed * (0.35 + rnd.nextDouble() * 0.65);
      return _Particle(
        pos: origin,
        vel: Offset(cos(angle) * v, sin(angle) * v - speed * 0.35),
        color: _palette[rnd.nextInt(_palette.length)],
        size: 5 + rnd.nextDouble() * (widget.big ? 8 : 5),
        shape: _Shape.values[rnd.nextInt(_Shape.values.length)],
        spin: (rnd.nextDouble() - 0.5) * 14,
        phase: rnd.nextDouble() * pi * 2,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        _particles ??= _build(Size(box.maxWidth, box.maxHeight));
        return AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(
              _particles!,
              _c.value * _total.inMilliseconds / 1000,
              _c.value,
            ),
          ),
        );
      },
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.particles, this.seconds, this.progress);

  final List<_Particle> particles;
  final double seconds;
  final double progress;

  static const _gravity = 1100.0;
  static const _drag = 1.6;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = progress < 0.7
        ? 1.0
        : (1 - (progress - 0.7) / 0.3).clamp(0.0, 1.0);
    for (final p in particles) {
      // Intégration simple avec frottement : x(t) = x0 + v/d (1 - e^{-d t})
      final k = (1 - exp(-_drag * seconds)) / _drag;
      final dx = p.vel.dx * k;
      final dy = p.vel.dy * k + 0.5 * _gravity * seconds * seconds * 0.55;
      final pos = p.pos + Offset(dx + sin(seconds * 3 + p.phase) * 6, dy);
      if (pos.dy > size.height + 40) continue;

      final paint = Paint()..color = p.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.phase + p.spin * seconds);
      switch (p.shape) {
        case _Shape.rect:
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.6,
            ),
            paint,
          );
        case _Shape.circle:
          canvas.drawCircle(Offset.zero, p.size * 0.38, paint);
        case _Shape.ribbon:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: p.size * 1.6,
                height: p.size * 0.35,
              ),
              const Radius.circular(2),
            ),
            paint,
          );
        case _Shape.star:
          canvas.drawPath(_star(p.size * 0.7), paint);
      }
      canvas.restore();
    }
  }

  Path _star(double r) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.45;
      final a = -pi / 2 + i * pi / 5;
      final pt = Offset(cos(a) * rad, sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.seconds != seconds;
}
