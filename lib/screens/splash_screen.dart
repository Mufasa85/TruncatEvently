import 'dart:math';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/routes.dart';
import '../widgets/logo.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat();

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 2800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        fadeScaleRoute(
          const OnboardingScreen(),
          duration: const Duration(milliseconds: 700),
        ),
      );
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _wave.dispose();
    super.dispose();
  }

  Animation<double> _iv(
    double a,
    double b, [
    Curve curve = Curves.easeOutCubic,
  ]) => CurvedAnimation(
    parent: _intro,
    curve: Interval(a, b, curve: curve),
  );

  @override
  Widget build(BuildContext context) {
    final logoAnim = _iv(0.0, 0.6, Curves.elasticOut);
    final textAnim = _iv(0.4, 0.8);
    final tagAnim = _iv(0.6, 1.0);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Vagues animées
          AnimatedBuilder(
            animation: _wave,
            builder: (context, _) =>
                CustomPaint(painter: _WavePainter(_wave.value, context.isDark)),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: logoAnim,
                  child: RotationTransition(
                    turns: Tween(begin: -0.06, end: 0.0).animate(logoAnim),
                    child: const EventlyLogo(size: 130),
                  ),
                ),
                const SizedBox(height: 8),
                FadeTransition(
                  opacity: textAnim,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.4),
                      end: Offset.zero,
                    ).animate(textAnim),
                    child: const EventlyWordmark(fontSize: 46),
                  ),
                ),
                const SizedBox(height: 6),
                FadeTransition(
                  opacity: tagAnim,
                  child: Text(
                    'Découvrez. Participez. Profitez.',
                    style: TextStyle(fontSize: 14, color: context.ev.muted),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: MediaQuery.of(context).size.height * 0.2,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: tagAnim,
              child: const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.t, this.dark);
  final double t;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final w = size.width;

    void wave(double base, double amp, double phase, List<Color> colors) {
      final path = Path()..moveTo(0, h);
      path.lineTo(0, h * base);
      for (double x = 0; x <= w; x += 6) {
        final y = h * base + sin((x / w * 2 * pi) + t * 2 * pi + phase) * amp;
        path.lineTo(x, y);
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            colors: colors,
          ).createShader(Rect.fromLTWH(0, h * base - amp, w, h)),
      );
    }

    wave(0.82, 14, 1.2, [
      AppColors.accent.withValues(alpha: 0.85),
      AppColors.secondary,
    ]);
    wave(0.87, 12, 0.0, [AppColors.secondary, AppColors.primary]);
    wave(0.93, 9, 2.4, [AppColors.primary, const Color(0xFFBE123C)]);

    // Coin haut-gauche décoratif (version claire)
    if (!dark) {
      canvas.drawCircle(
        Offset(-w * 0.05, -h * 0.02),
        w * 0.42,
        Paint()
          ..shader = const LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
          ).createShader(Rect.fromLTWH(0, 0, w * 0.5, w * 0.5)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) =>
      old.t != t || old.dark != dark;
}
