import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/actions.dart';
import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/animations.dart';
import '../widgets/confetti.dart';
import '../widgets/event_art.dart';
import '../widgets/event_cards.dart';
import '../widgets/heart_button.dart';
import '../widgets/primary_button.dart';
import '../widgets/toast.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({
    super.key,
    required this.event,
    required this.heroTag,
  });

  final EventItem event;
  final String heroTag;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final _scroll = ScrollController();
  bool _buying = false;
  bool _success = false;

  static const double _headerHeight = 320;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _reserve() async {
    final app = AppScope.of(context);
    final event = widget.event;

    if (app.hasTicket(event.id)) {
      Navigator.of(context).pop('tickets');
      return;
    }

    final first = app.isFirstReservation;
    setState(() => _buying = true);
    await app.buyTicket(event);
    if (!mounted) return;

    setState(() {
      _buying = false;
      _success = true;
    });
    Celebrate.confetti(context, big: true);
    AppToast.show(
      context,
      ToastType.success,
      '🎉 Billet réservé avec succès',
      message: event.title,
    );

    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    setState(() => _success = false);
    AppToast.show(
      context,
      ToastType.info,
      '🎟️ Votre ticket est disponible',
      message: 'Retrouvez-le dans « Mes billets ».',
    );

    if (first) {
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;
      _showBadge();
    }
  }

  void _showBadge() {
    HapticFeedback.heavyImpact();
    Celebrate.confetti(context, big: true);
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Badge',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (ctx, _, __) => const _BadgeDialog(),
      transitionBuilder: (ctx, anim, _, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
        child: FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final e = widget.event;
    final hasTicket = app.hasTicket(e.id);
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Stack(
        children: [
          // Fond « flou » : halos de couleurs de l'événement
          Positioned.fill(child: _GlowBackground(colors: e.colors)),
          Positioned.fill(
            child: ListView(
              controller: _scroll,
              padding: EdgeInsets.zero,
              physics: const BouncingScrollPhysics(),
              children: [
                _Header(
                  event: e,
                  heroTag: widget.heroTag,
                  controller: _scroll,
                  height: _headerHeight,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Reveal(
                        delay: const Duration(milliseconds: 250),
                        child: Text(
                          e.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Reveal(
                        delay: const Duration(milliseconds: 320),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppColors.accent,
                              size: 20,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              e.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '(${e.reviews})',
                              style: TextStyle(color: context.ev.muted),
                            ),
                            if (e.almostFull) ...[
                              const Spacer(),
                              const StatusBadge(
                                label: 'Bientôt complet',
                                icon: Icons.bolt_rounded,
                                color: AppColors.secondary,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Reveal(
                        delay: const Duration(milliseconds: 380),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.place_rounded,
                              color: AppColors.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${e.venue}, ${e.city}',
                              style: TextStyle(
                                color: context.ev.muted,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Reveal(
                        delay: const Duration(milliseconds: 440),
                        child: Row(
                          children: [
                            Expanded(
                              child: _InfoCard(
                                icon: Icons.calendar_month_rounded,
                                title: e.dateLabel,
                                subtitle: e.time,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _InfoCard(
                                icon: Icons.place_rounded,
                                title: e.venue,
                                subtitle: e.city,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Reveal(
                        delay: const Duration(milliseconds: 500),
                        child: const Text(
                          'À propos',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Reveal(
                        delay: const Duration(milliseconds: 560),
                        child: Text(
                          e.description,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.55,
                            color: context.ev.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Boutons flottants (verre dépoli)
          Positioned(
            top: top + 8,
            left: 16,
            right: 16,
            child: Reveal(
              offset: const Offset(0, -16),
              delay: const Duration(milliseconds: 200),
              child: Row(
                children: [
                  _GlassButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  _GlassButton(
                    icon: Icons.ios_share_rounded,
                    onTap: () async {
                      await Clipboard.setData(
                        ClipboardData(text: 'evently://event/${e.id}'),
                      );
                      if (context.mounted) {
                        AppToast.show(
                          context,
                          ToastType.info,
                          '🔗 Lien copié',
                          message: e.title,
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 10),
                  HeartButton(
                    active: app.isFavorite(e.id),
                    filledBackground: true,
                    size: 20,
                    onPressed: (c) =>
                        toggleFavoriteWithFx(context, e, origin: c),
                  ),
                ],
              ),
            ),
          ),

          // Barre de réservation
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Reveal(
              offset: const Offset(0, 60),
              delay: const Duration(milliseconds: 300),
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  20,
                  14,
                  20,
                  14 + MediaQuery.of(context).padding.bottom,
                ),
                decoration: BoxDecoration(
                  color: context.ev.surface,
                  border: Border(top: BorderSide(color: context.ev.border)),
                  boxShadow: [
                    BoxShadow(
                      color: context.ev.shadow,
                      blurRadius: 24,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'À partir de',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.ev.muted,
                          ),
                        ),
                        Text(
                          e.priceLabel,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Pulse(
                        enabled: !_buying && !_success && !hasTicket,
                        child: PrimaryButton(
                          label: hasTicket
                              ? 'Voir mon billet'
                              : 'Réserver maintenant',
                          loading: _buying,
                          success: _success,
                          onPressed: _reserve,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.event,
    required this.heroTag,
    required this.controller,
    required this.height,
  });

  final EventItem event;
  final String heroTag;
  final ScrollController controller;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(32),
              ),
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, child) {
                  final off = controller.hasClients ? controller.offset : 0.0;
                  final stretch = off < 0 ? -off / 500 : 0.0;
                  return Transform.translate(
                    offset: Offset(0, off > 0 ? off * 0.45 : 0),
                    child: Transform.scale(scale: 1 + stretch, child: child),
                  );
                },
                // Zoom progressif à l'ouverture
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1.22, end: 1.0),
                  duration: const Duration(milliseconds: 1400),
                  curve: Curves.easeOutCubic,
                  builder: (context, z, child) =>
                      Transform.scale(scale: z, child: child),
                  child: Hero(
                    tag: heroTag,
                    child: EventArt(event: event),
                  ),
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x66000000),
                      Colors.transparent,
                      Color(0x55000000),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            bottom: 18,
            child: Reveal(
              delay: const Duration(milliseconds: 300),
              scaleFrom: 0.6,
              child: DateBadge(event: event, large: true),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowBackground extends StatelessWidget {
  const _GlowBackground({required this.colors});
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    return Stack(
      children: [
        ColoredBox(color: bg),
        Positioned(top: -120, left: -100, child: _glow(colors[0], 340)),
        Positioned(
          top: 180,
          right: -140,
          child: _glow(colors.length > 1 ? colors[1] : colors[0], 320),
        ),
      ],
    );
  }

  Widget _glow(Color c, double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [c.withValues(alpha: 0.28), c.withValues(alpha: 0)],
      ),
    ),
  );
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      radius: 22,
      scale: 0.9,
      onTap: onTap,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: 40,
            height: 40,
            color: Colors.black.withValues(alpha: 0.32),
            child: Icon(icon, color: Colors.white, size: 19),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.ev.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.ev.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.secondary, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: context.ev.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeDialog extends StatelessWidget {
  const _BadgeDialog();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 300,
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          decoration: BoxDecoration(
            color: context.ev.surface,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 1200),
                curve: Curves.elasticOut,
                builder: (context, t, child) => Transform.rotate(
                  angle: (1 - t) * 1.2,
                  child: Transform.scale(scale: t, child: child),
                ),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.brandWarm,
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: Colors.white,
                    size: 58,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Badge obtenu ! 🏅',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                'Première réservation',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.ev.muted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Bienvenue dans la communauté TruncatEvently !',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: context.ev.muted),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Génial !',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
