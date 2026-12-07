import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// Logo Evently : billet incliné avec étoile + swoosh orange.
class EventlyLogo extends StatelessWidget {
  const EventlyLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _LogoPainter()),
  );
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.save();
    canvas.translate(s / 2, s * 0.46);
    canvas.rotate(-0.28);

    final w = s * 0.74;
    final h = s * 0.5;
    final rect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(s * 0.1)));

    // Encoches latérales
    final notch = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(rect.left, 0), radius: s * 0.075),
      )
      ..addOval(
        Rect.fromCircle(center: Offset(rect.right, 0), radius: s * 0.075),
      );
    final ticket = Path.combine(PathOperation.difference, body, notch);

    canvas.drawShadow(
      ticket,
      AppColors.primary.withValues(alpha: 0.5),
      8,
      true,
    );
    canvas.drawPath(
      ticket,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFB7185), AppColors.primary, Color(0xFFBE123C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );

    // Pointillés
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = s * 0.012;
    for (var i = 0; i < 6; i++) {
      final y = rect.top + h * 0.12 + i * h * 0.15;
      canvas.drawLine(
        Offset(rect.right - w * 0.24, y),
        Offset(rect.right - w * 0.24, y + h * 0.07),
        dash,
      );
    }

    // Étoile
    final star = Path();
    final r = h * 0.34;
    final c = Offset(-w * 0.07, 0);
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.45;
      final a = -pi / 2 + i * pi / 5;
      final p = c + Offset(cos(a) * rad, sin(a) * rad);
      if (i == 0) {
        star.moveTo(p.dx, p.dy);
      } else {
        star.lineTo(p.dx, p.dy);
      }
    }
    star.close();
    canvas.drawPath(star, Paint()..color = Colors.white);
    canvas.restore();

    // Swoosh
    final swoosh = Path()
      ..moveTo(s * 0.06, s * 0.78)
      ..quadraticBezierTo(s * 0.5, s * 1.02, s * 0.97, s * 0.5)
      ..quadraticBezierTo(s * 0.62, s * 0.86, s * 0.06, s * 0.78);
    canvas.drawPath(
      swoosh,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppColors.secondary, AppColors.accent],
        ).createShader(Rect.fromLTWH(0, s * 0.5, s, s * 0.5)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Texte « Evently » avec le « ly » en rouge.
class EventlyWordmark extends StatelessWidget {
  const EventlyWordmark({super.key, this.fontSize = 44});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.onSurface;
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          letterSpacing: -1,
          color: base,
        ),
        children: const [
          TextSpan(text: 'Event'),
          TextSpan(
            text: 'ly',
            style: TextStyle(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
