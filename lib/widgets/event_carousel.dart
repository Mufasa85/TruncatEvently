import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../data/models.dart';
import 'animations.dart';
import 'event_art.dart';

/// Carrousel « cover flow » :
/// - swipe horizontal fluide, effet de profondeur (rotation 3D + scale)
/// - carte active agrandie, zoom léger sur l'image
/// - auto-play, mis en pause au toucher
/// - dots animés
class EventCarousel extends StatefulWidget {
  const EventCarousel({
    super.key,
    required this.events,
    required this.heroPrefix,
    required this.onOpen,
    this.height = 190,
    this.autoPlay = true,
  });

  final List<EventItem> events;
  final String heroPrefix;
  final void Function(EventItem event, String heroTag) onOpen;
  final double height;
  final bool autoPlay;

  @override
  State<EventCarousel> createState() => _EventCarouselState();
}

class _EventCarouselState extends State<EventCarousel> {
  late final PageController _pc = PageController(viewportFraction: 0.84);
  Timer? _timer;
  Timer? _resume;
  double _page = 0;
  bool _touching = false;

  @override
  void initState() {
    super.initState();
    _pc.addListener(() {
      final p = _pc.hasClients ? (_pc.page ?? 0) : 0.0;
      if (p != _page) setState(() => _page = p);
    });
    _startAuto();
  }

  void _startAuto() {
    _timer?.cancel();
    if (!widget.autoPlay || widget.events.length < 2) return;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_touching || !_pc.hasClients) return;
      final next = (_pc.page ?? 0).round() + 1;
      _pc.animateToPage(
        next % widget.events.length,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _pause() {
    _touching = true;
    _resume?.cancel();
  }

  void _resumeLater() {
    _resume?.cancel();
    _resume = Timer(
      const Duration(milliseconds: 2500),
      () => _touching = false,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _resume?.cancel();
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.events.length;
    final current = _page.round().clamp(0, n - 1);

    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: Listener(
            onPointerDown: (_) => _pause(),
            onPointerUp: (_) => _resumeLater(),
            onPointerCancel: (_) => _resumeLater(),
            child: PageView.builder(
              controller: _pc,
              itemCount: n,
              clipBehavior: Clip.none,
              itemBuilder: (context, i) {
                final delta = (_page - i).clamp(-1.0, 1.0);
                final abs = delta.abs();
                final scale = 1 - 0.12 * abs;
                final e = widget.events[i];
                final tag = '${widget.heroPrefix}-${e.id}';
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateY(delta * 0.28)
                    ..scale(scale, scale),
                  child: Opacity(
                    opacity: 1 - 0.35 * abs,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: _CarouselCard(
                        event: e,
                        heroTag: tag,
                        zoom: 1 + 0.10 * (1 - abs),
                        onTap: () => widget.onOpen(e, tag),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < n; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == current ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == current
                      ? AppColors.primary
                      : AppColors.primary.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _CarouselCard extends StatelessWidget {
  const _CarouselCard({
    required this.event,
    required this.heroTag,
    required this.zoom,
    required this.onTap,
  });

  final EventItem event;
  final String heroTag;
  final double zoom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cat = categoryById(event.categoryId);
    return Pressable(
      radius: 22,
      shadow: true,
      scale: 0.97,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: heroTag,
              child: Transform.scale(
                scale: zoom,
                child: EventArt(event: event),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC000000)],
                  stops: [0.35, 1],
                ),
              ),
            ),
            Positioned(
              left: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _LiveDot(),
                    const SizedBox(width: 5),
                    Text(
                      '${cat.label.toUpperCase().replaceAll('CONCERTS', 'CONCERT')} LIVE',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 64,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    event.title.replaceFirst('Concert ', ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.event_rounded,
                        size: 13,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${event.dateLabel} • ${event.venue}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: Pulse(
                glow: AppColors.accent,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveDot extends StatefulWidget {
  const _LiveDot();

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: Tween(begin: 0.3, end: 1.0).animate(_c),
    child: Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    ),
  );
}
