import 'dart:math';

import 'package:flutter/material.dart';

import '../core/actions.dart';
import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/routes.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import '../widgets/event_cards.dart';
import '../widgets/event_carousel.dart';
import '../widgets/heart_button.dart';
import '../widgets/toast.dart';
import 'categories_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  String? _category;

  @override
  void initState() {
    super.initState();
    _simulateLoad(const Duration(milliseconds: 1300));
  }

  /// Simule un chargement réseau (à remplacer par ton vrai appel API).
  Future<void> _simulateLoad(Duration d) async {
    if (!mounted) return;
    setState(() => _loading = true);
    await Future<void>.delayed(d);
    if (mounted) setState(() => _loading = false);
  }

  String get _greeting => DateTime.now().hour >= 18 ? 'Bonsoir !' : 'Bonjour !';

  Future<void> _openCategories() async {
    final shell = ShellScope.maybeOf(context);
    final picked = await Navigator.of(
      context,
    ).push<bool>(slideUpRoute(const CategoriesScreen()));
    if (picked == true) shell?.goToTab(1);
  }

  @override
  Widget build(BuildContext context) {
    final events = kEvents;
    final popular = [...events]..sort((a, b) => b.rating.compareTo(a.rating));
    final forYou = _category == null
        ? events
        : events.where((e) => e.categoryId == _category).toList();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: context.ev.surface,
        displacement: 36,
        onRefresh: () => _simulateLoad(const Duration(milliseconds: 1100)),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.only(top: 12, bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _Header(greeting: _greeting),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Reveal(
                delay: const Duration(milliseconds: 120),
                child: _SearchBar(
                  onTap: () => ShellScope.maybeOf(context)?.goToTab(1),
                ),
              ),
            ),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              switchInCurve: Curves.easeOut,
              child: _loading
                  ? const _HomeSkeleton(key: ValueKey('skeleton'))
                  : Column(
                      key: const ValueKey('content'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Reveal(
                          delay: const Duration(milliseconds: 80),
                          child: EventCarousel(
                            events: events.take(4).toList(),
                            heroPrefix: 'home-carousel',
                            onOpen: (e, tag) => openEvent(context, e, tag),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Reveal(
                            delay: const Duration(milliseconds: 200),
                            child: SectionHeader(
                              title: 'Catégories',
                              action: 'Voir tout',
                              onAction: _openCategories,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 46,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: kCategories.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, i) {
                              final c = kCategories[i];
                              return Reveal(
                                delay: stagger(i, stepMs: 50),
                                offset: const Offset(24, 0),
                                child: CategoryChip(
                                  category: c,
                                  selected: _category == c.id,
                                  onTap: () => setState(
                                    () => _category = _category == c.id
                                        ? null
                                        : c.id,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Reveal(
                            delay: const Duration(milliseconds: 260),
                            child: SectionHeader(
                              title: 'Événements populaires',
                              action: 'Voir tout',
                              onAction: () =>
                                  ShellScope.maybeOf(context)?.goToTab(1),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 214,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            itemCount: min(5, popular.length),
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, i) {
                              final e = popular[i];
                              final tag = 'home-popular-${e.id}';
                              return Reveal(
                                delay: stagger(i, stepMs: 90),
                                offset: const Offset(40, 0),
                                child: PopularEventCard(
                                  event: e,
                                  heroTag: tag,
                                  rank: i + 1,
                                  onTap: () => openEvent(context, e, tag),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Reveal(
                            delay: const Duration(milliseconds: 320),
                            child: const SectionHeader(title: 'Pour vous'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          child: Padding(
                            key: ValueKey(_category ?? 'all'),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: forYou.isEmpty
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 28,
                                    ),
                                    child: Center(
                                      child: Text(
                                        'Aucun événement dans cette catégorie pour le moment.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: context.ev.muted,
                                        ),
                                      ),
                                    ),
                                  )
                                : Column(
                                    children: [
                                      for (var i = 0; i < forYou.length; i++)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          child: Reveal(
                                            delay: stagger(i),
                                            child: _ForYouTile(
                                              event: forYou[i],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ForYouTile extends StatelessWidget {
  const _ForYouTile({required this.event});
  final EventItem event;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final tag = 'home-foryou-${event.id}';
    return EventListTile(
      event: event,
      heroTag: tag,
      onTap: () => openEvent(context, event, tag),
      trailing: HeartButton(
        active: app.isFavorite(event.id),
        onPressed: (c) => toggleFavoriteWithFx(context, event, origin: c),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.greeting});
  final String greeting;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Reveal(
              child: Row(
                children: [
                  const Icon(
                    Icons.place_rounded,
                    color: AppColors.secondary,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Kinshasa',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: context.ev.muted,
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: context.ev.muted,
                  ),
                ],
              ),
            ),
            const Spacer(),
            const _Bell(),
          ],
        ),
        const SizedBox(height: 14),
        Reveal(
          delay: const Duration(milliseconds: 60),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                greeting,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 8),
              const _WavingHand(),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Reveal(
          delay: const Duration(milliseconds: 110),
          child: Text(
            "Quels événements vous\nintéressent aujourd'hui ?",
            style: TextStyle(
              fontSize: 15,
              height: 1.35,
              color: context.ev.muted,
            ),
          ),
        ),
      ],
    );
  }
}

/// 👋 qui salue quelques fois au chargement.
class _WavingHand extends StatefulWidget {
  const _WavingHand();

  @override
  State<_WavingHand> createState() => _WavingHandState();
}

class _WavingHandState extends State<_WavingHand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final fade = 1 - Curves.easeIn.transform(_c.value);
        return Transform.rotate(
          alignment: Alignment.bottomRight,
          angle: sin(_c.value * pi * 6) * 0.45 * fade,
          child: child,
        );
      },
      child: const Text('👋', style: TextStyle(fontSize: 28)),
    );
  }
}

class _Bell extends StatefulWidget {
  const _Bell();

  @override
  State<_Bell> createState() => _BellState();
}

class _BellState extends State<_Bell> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _c.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Pressable(
      radius: 24,
      onTap: () {
        _c.forward(from: 0);
        AppToast.show(
          context,
          ToastType.warning,
          '⚡ Événement bientôt complet',
          message: 'Concert Afro Music Fest : plus que quelques places !',
        );
      },
      child: SizedBox(
        width: 46,
        height: 46,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _c,
              builder: (context, child) => Transform.rotate(
                alignment: Alignment.topCenter,
                angle: sin(_c.value * pi * 5) * 0.4 * (1 - _c.value),
                child: child,
              ),
              child: const Icon(Icons.notifications_none_rounded, size: 28),
            ),
            Positioned(
              right: 6,
              top: 4,
              child: Container(
                width: 17,
                height: 17,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  '3',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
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

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      radius: 16,
      scale: 0.98,
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: context.ev.surfaceHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded, color: context.ev.muted, size: 22),
            const SizedBox(width: 10),
            Text(
              'Rechercher un événement...',
              style: TextStyle(color: context.ev.muted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(height: 190, radius: 22),
            const SizedBox(height: 22),
            const SkeletonBox(width: 150, height: 18),
            const SizedBox(height: 14),
            const Row(
              children: [
                SkeletonBox(width: 110, height: 42, radius: 30),
                SizedBox(width: 10),
                SkeletonBox(width: 130, height: 42, radius: 30),
                SizedBox(width: 10),
                SkeletonBox(width: 100, height: 42, radius: 30),
              ],
            ),
            const SizedBox(height: 24),
            const SkeletonBox(width: 200, height: 18),
            const SizedBox(height: 14),
            const Row(
              children: [
                SkeletonBox(width: 170, height: 190, radius: 18),
                SizedBox(width: 14),
                SkeletonBox(width: 170, height: 190, radius: 18),
              ],
            ),
            const SizedBox(height: 24),
            const SkeletonBox(width: 120, height: 18),
            const SizedBox(height: 14),
            for (var i = 0; i < 3; i++) ...[
              const SkeletonBox(height: 84, radius: 18),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
