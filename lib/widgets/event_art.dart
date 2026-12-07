import 'dart:math';

import 'package:flutter/material.dart';

import '../data/models.dart';

/// Illustration d'un événement.
///
/// Si [EventItem.imageUrl] est renseigné, la vraie photo est affichée (avec un
/// fondu à l'apparition et l'illustration générée comme placeholder / repli).
/// Sinon on dessine une affiche stylisée aux couleurs de l'événement, ce qui
/// permet à l'app de fonctionner hors-ligne sans aucun asset.
class EventArt extends StatelessWidget {
  const EventArt({super.key, required this.event, this.fit = BoxFit.cover});

  final EventItem event;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final art = _ArtCanvas(event: event);
    final url = event.imageUrl;
    if (url == null) return art;
    return Stack(
      fit: StackFit.expand,
      children: [
        art,
        Image.network(
          url,
          fit: fit,
          frameBuilder: (context, child, frame, sync) => AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            child: child,
          ),
          errorBuilder: (context, error, stack) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _ArtCanvas extends StatefulWidget {
  const _ArtCanvas({required this.event});
  final EventItem event;

  @override
  State<_ArtCanvas> createState() => _ArtCanvasState();
}

class _ArtCanvasState extends State<_ArtCanvas>
    with SingleTickerProviderStateMixin {
  // Légère respiration des faisceaux lumineux.
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _ArtPainter(widget.event.art, widget.event.colors, _c.value),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.style, this.colors, this.t);

  final ArtStyle style;
  final List<Color> colors;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final c0 = colors[0];
    final c1 = colors[1];
    final c2 = colors.length > 2 ? colors[2] : colors[1];

    // Fond
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(c0, Colors.black, 0.35)!,
            Color.lerp(c1, Colors.black, 0.55)!,
            Color.lerp(c2, Colors.black, 0.7)!,
          ],
        ).createShader(rect),
    );

    switch (style) {
      case ArtStyle.stage:
      case ArtStyle.crowd:
        _beams(canvas, size, c0, c1);
        _crowd(canvas, size);
      case ArtStyle.mic:
        _beams(canvas, size, c1, c2);
        _mic(canvas, size);
      case ArtStyle.pitch:
        _pitch(canvas, size);
      case ArtStyle.tech:
        _tech(canvas, size, c0, c2);
      case ArtStyle.gallery:
        _beams(canvas, size, c0, c2);
      case ArtStyle.food:
        _food(canvas, size, c0, c1);
      case ArtStyle.game:
        _game(canvas, size, c0, c1);
    }

    // Vignettage pour la lisibilité du texte au-dessus.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 1.1,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.35)],
        ).createShader(rect),
    );
  }

  void _beams(Canvas canvas, Size s, Color a, Color b) {
    final sway = sin(t * 2 * pi) * 0.12;
    for (var i = 0; i < 5; i++) {
      final x = s.width * (0.1 + i * 0.2);
      final angle = (i.isEven ? -1 : 1) * (0.25 + sway);
      final path = Path()
        ..moveTo(x, -4)
        ..lineTo(x + s.height * tan(angle) - s.width * 0.09, s.height)
        ..lineTo(x + s.height * tan(angle) + s.width * 0.09, s.height)
        ..close();
      final color = i.isEven ? a : b;
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.65),
              color.withValues(alpha: 0.0),
            ],
          ).createShader(Offset.zero & s),
      );
    }
    // Halo central
    canvas.drawCircle(
      Offset(s.width * 0.5, s.height * 0.05),
      s.shortestSide * 0.35,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                Colors.white.withValues(alpha: 0.45),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(s.width * 0.5, s.height * 0.05),
                radius: s.shortestSide * 0.35,
              ),
            ),
    );
  }

  void _crowd(Canvas canvas, Size s) {
    final paint = Paint()..color = Colors.black.withValues(alpha: 0.85);
    final rnd = Random(7);
    final n = max(6, (s.width / 22).round());
    for (var i = 0; i < n; i++) {
      final x = s.width * (i + 0.5) / n + rnd.nextDouble() * 6 - 3;
      final bob = sin((t * 2 * pi) + i) * 1.5;
      final r = s.shortestSide * (0.045 + rnd.nextDouble() * 0.02);
      final y = s.height * (0.86 + rnd.nextDouble() * 0.05) + bob;
      canvas.drawCircle(Offset(x, y), r, paint);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, y + r * 2.2),
            width: r * 2.6,
            height: r * 3.4,
          ),
          Radius.circular(r),
        ),
        paint,
      );
      // bras levé
      if (i % 3 == 0) {
        canvas.drawLine(
          Offset(x + r, y + r),
          Offset(x + r * 2, y - r * 2 + bob),
          Paint()
            ..color = paint.color
            ..strokeWidth = r * 0.6
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  void _mic(Canvas canvas, Size s) {
    final cx = s.width * 0.5;
    final top = s.height * 0.28;
    final w = s.shortestSide * 0.16;
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, top + w), width: w, height: w * 1.9),
      Radius.circular(w / 2),
    );
    canvas.drawRRect(
      body,
      Paint()..color = Colors.black.withValues(alpha: 0.85),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.35),
    );
    final stand = Paint()
      ..color = Colors.black.withValues(alpha: 0.85)
      ..strokeWidth = w * 0.18
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, top + w * 2), Offset(cx, s.height), stand);
  }

  void _pitch(Canvas canvas, Size s) {
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          0,
          s.height * 0.4 + i * s.height * 0.1,
          s.width,
          s.height * 0.05,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.05),
      );
    }
    canvas.drawCircle(
      Offset(s.width / 2, s.height * 0.72),
      s.shortestSide * 0.2,
      line,
    );
    canvas.drawLine(
      Offset(0, s.height * 0.72),
      Offset(s.width, s.height * 0.72),
      line,
    );
    // Ballon
    final bx = s.width * (0.3 + 0.4 * ((sin(t * 2 * pi) + 1) / 2));
    canvas.drawCircle(
      Offset(bx, s.height * 0.58),
      s.shortestSide * 0.07,
      Paint()..color = Colors.white,
    );
    // Projecteurs
    for (final x in [0.12, 0.88]) {
      canvas.drawCircle(
        Offset(s.width * x, s.height * 0.1),
        s.shortestSide * 0.22,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.7),
                  Colors.transparent,
                ],
              ).createShader(
                Rect.fromCircle(
                  center: Offset(s.width * x, s.height * 0.1),
                  radius: s.shortestSide * 0.22,
                ),
              ),
      );
    }
  }

  void _tech(Canvas canvas, Size s, Color a, Color b) {
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    const step = 22.0;
    for (double x = 0; x < s.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, s.height), grid);
    }
    for (double y = 0; y < s.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(s.width, y), grid);
    }
    final rnd = Random(3);
    final nodes = List.generate(
      9,
      (_) => Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height),
    );
    final link = Paint()
      ..color = b.withValues(alpha: 0.5)
      ..strokeWidth = 1.2;
    for (var i = 0; i < nodes.length; i++) {
      for (var j = i + 1; j < nodes.length; j++) {
        if ((nodes[i] - nodes[j]).distance < s.shortestSide * 0.7) {
          canvas.drawLine(nodes[i], nodes[j], link);
        }
      }
    }
    for (var i = 0; i < nodes.length; i++) {
      final pulse = 1 + 0.35 * sin(t * 2 * pi + i);
      canvas.drawCircle(
        nodes[i],
        3.5 * pulse,
        Paint()..color = Colors.white.withValues(alpha: 0.9),
      );
      canvas.drawCircle(
        nodes[i],
        9 * pulse,
        Paint()..color = a.withValues(alpha: 0.25),
      );
    }
  }

  void _food(Canvas canvas, Size s, Color a, Color b) {
    final rnd = Random(11);
    for (var i = 0; i < 7; i++) {
      final c = Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height);
      final r = s.shortestSide * (0.08 + rnd.nextDouble() * 0.12);
      canvas.drawCircle(
        c,
        r,
        Paint()..color = (i.isEven ? a : b).withValues(alpha: 0.35),
      );
      canvas.drawCircle(
        c,
        r * 0.6,
        Paint()..color = Colors.white.withValues(alpha: 0.12),
      );
    }
    _beams(canvas, s, a, b);
  }

  void _game(Canvas canvas, Size s, Color a, Color b) {
    final rnd = Random(5);
    for (var i = 0; i < 14; i++) {
      final p = Offset(rnd.nextDouble() * s.width, rnd.nextDouble() * s.height);
      final rot = t * 2 * pi * (i.isEven ? 1 : -1) * 0.5 + i;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(rot);
      final size = s.shortestSide * (0.04 + rnd.nextDouble() * 0.05);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: size, height: size),
        Paint()
          ..color = (i.isEven ? a : b).withValues(alpha: 0.5)
          ..style = i % 3 == 0 ? PaintingStyle.stroke : PaintingStyle.fill
          ..strokeWidth = 2,
      );
      canvas.restore();
    }
    _beams(canvas, s, a, b);
  }

  @override
  bool shouldRepaint(covariant _ArtPainter old) =>
      old.t != t || old.style != style;
}
