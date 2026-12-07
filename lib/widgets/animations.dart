import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';

/// Apparition progressive : fade + slide + scale, avec délai (stagger).
/// Comme les listes sont construites paresseusement, l'animation se joue
/// quand l'élément entre à l'écran pendant le scroll.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 650),
    this.offset = const Offset(0, 28),
    this.scaleFrom = 0.96,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final double scaleFrom;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final t = _curve.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(
              widget.offset.dx * (1 - t),
              widget.offset.dy * (1 - t),
            ),
            child: Transform.scale(
              scale: widget.scaleFrom + (1 - widget.scaleFrom) * t,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Retourne un délai en cascade pour l'index [i].
Duration stagger(int i, {int stepMs = 70, int maxSteps = 8}) =>
    Duration(milliseconds: stepMs * (i > maxSteps ? maxSteps : i));

/// Carte / bouton interactif : scale au clic, légère rotation, ombre dynamique,
/// ripple, retour haptique à l'appui long.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.96,
    this.tilt = 0.0,
    this.radius = 18,
    this.shadow = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;

  /// Rotation en tours (0.004 ≈ 1,4°). 0 = pas de rotation.
  final double tilt;
  final double radius;

  /// Ombre dynamique qui se réduit quand on appuie.
  final bool shadow;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.radius);
    final shadowColor = context.ev.shadow;

    Widget content = Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: radius,
              onTap: widget.onTap,
              onLongPress: widget.onLongPress == null
                  ? null
                  : () {
                      HapticFeedback.mediumImpact();
                      widget.onLongPress!();
                    },
              onHighlightChanged: (v) {
                if (_down != v) setState(() => _down = v);
              },
            ),
          ),
        ),
      ],
    );

    if (widget.shadow) {
      content = AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: _down ? 6 : 18,
              offset: Offset(0, _down ? 2 : 8),
            ),
          ],
        ),
        child: content,
      );
    }

    return AnimatedRotation(
      turns: _down ? widget.tilt : 0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: content,
      ),
    );
  }
}

/// Fait « rebondir » son enfant chaque fois que [trigger] passe à true.
class BounceOnActive extends StatefulWidget {
  const BounceOnActive({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<BounceOnActive> createState() => _BounceOnActiveState();
}

class _BounceOnActiveState extends State<BounceOnActive>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.82), weight: 20),
    TweenSequenceItem(
      tween: Tween(
        begin: 0.82,
        end: 1.18,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.18,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 40,
    ),
  ]).animate(_c);

  @override
  void didUpdateWidget(covariant BounceOnActive old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}

/// Pulsation continue (bouton « Réserver maintenant »).
class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.child, this.enabled = true, this.glow});

  final Widget child;
  final bool enabled;
  final Color? glow;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.enabled) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant Pulse old) {
    super.didUpdateWidget(old);
    if (widget.enabled && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!widget.enabled && _c.isAnimating) {
      _c.animateTo(0, duration: const Duration(milliseconds: 200));
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glow = widget.glow ?? Theme.of(context).colorScheme.primary;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_c.value);
        return Transform.scale(
          scale: 1 + 0.035 * t,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: glow.withValues(alpha: 0.18 + 0.30 * t),
                  blurRadius: 10 + 16 * t,
                  spreadRadius: 1 + 2 * t,
                ),
              ],
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// Effet shimmer pour les squelettes de chargement.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.ev.surfaceHigh;
    final highlight = context.isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white.withValues(alpha: 0.95);
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) {
            return LinearGradient(
              colors: [base, Color.alphaBlend(highlight, base), base],
              stops: const [0.25, 0.5, 0.75],
              begin: const Alignment(-1.0, -0.3),
              end: const Alignment(1.0, 0.3),
              transform: _SlideGradient(_c.value * 3 - 1.5),
            ).createShader(rect);
          },
          child: child,
        );
      },
    );
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.percent);
  final double percent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * percent, 0, 0);
}

/// Bloc gris arrondi à placer dans un [Shimmer].
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height, this.radius = 12});

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Parallax : l'enfant se déplace plus lentement que le scroll.
class Parallax extends StatefulWidget {
  const Parallax({super.key, required this.child, this.extent = 28});

  final Widget child;

  /// Amplitude maximale du décalage en pixels.
  final double extent;

  @override
  State<Parallax> createState() => _ParallaxState();
}

class _ParallaxState extends State<Parallax> {
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pos = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (_position != pos) {
      _position?.removeListener(_onScroll);
      _position = pos;
      _position?.addListener(_onScroll);
    }
  }

  void _onScroll() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    super.dispose();
  }

  double _fraction() {
    final scrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
    final box = context.findRenderObject();
    final viewport = scrollable?.context.findRenderObject();
    if (box is! RenderBox ||
        viewport is! RenderBox ||
        !box.attached ||
        !box.hasSize) {
      return 0;
    }
    final dy = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final h = viewport.size.height;
    if (h == 0) return 0;
    // -1 (en haut) → 1 (en bas)
    return (((dy + box.size.height / 2) / h) * 2 - 1).clamp(-1.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final f = _position == null ? 0.0 : _fraction();
    return ClipRect(
      child: Transform.translate(
        offset: Offset(0, -f * widget.extent),
        child: Transform.scale(
          scale: 1.0 + widget.extent / 120,
          child: widget.child,
        ),
      ),
    );
  }
}
