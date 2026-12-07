import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../data/models.dart';
import 'animations.dart';
import 'event_art.dart';

/// Pastille de date (jour + mois) rouge.
class DateBadge extends StatelessWidget {
  const DateBadge({super.key, required this.event, this.large = false});

  final EventItem event;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 12 : 8,
        vertical: large ? 8 : 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(large ? 14 : 10),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${event.day}',
            style: TextStyle(
              color: Colors.white,
              fontSize: large ? 22 : 15,
              fontWeight: FontWeight.w900,
              height: 1.05,
            ),
          ),
          Text(
            event.month,
            style: TextStyle(
              color: Colors.white,
              fontSize: large ? 13 : 10,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class RatingChip extends StatelessWidget {
  const RatingChip({super.key, required this.rating, this.size = 12});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.star_rounded, size: size + 2, color: AppColors.accent),
      const SizedBox(width: 2),
      Text(
        rating.toStringAsFixed(1),
        style: TextStyle(fontSize: size, fontWeight: FontWeight.w700),
      ),
    ],
  );
}

/// Badge « Populaire » / « Bientôt complet ».
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: Colors.white),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

/// Carte « Événements populaires » (scroll horizontal).
class PopularEventCard extends StatelessWidget {
  const PopularEventCard({
    super.key,
    required this.event,
    required this.heroTag,
    required this.onTap,
    this.rank,
    this.width = 172,
  });

  final EventItem event;
  final String heroTag;
  final VoidCallback onTap;
  final int? rank;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Pressable(
        radius: 18,
        shadow: true,
        tilt: 0.004,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: context.ev.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.ev.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 100,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: Parallax(
                        extent: 10,
                        child: EventArt(event: event),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: DateBadge(event: event),
                    ),
                    if (rank != null)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: StatusBadge(
                          label: '#$rank',
                          icon: Icons.local_fire_department_rounded,
                          color: rank == 1
                              ? AppColors.primary
                              : AppColors.secondary,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 12,
                          color: context.ev.muted,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            event.venue,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: context.ev.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    RatingChip(rating: event.rating, size: 11),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ligne d'événement (écran Explorer + Favoris).
class EventListTile extends StatelessWidget {
  const EventListTile({
    super.key,
    required this.event,
    required this.heroTag,
    required this.onTap,
    required this.trailing,
    this.onLongPress,
  });

  final EventItem event;
  final String heroTag;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      radius: 18,
      shadow: true,
      scale: 0.97,
      tilt: 0.0025,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.ev.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.ev.border),
        ),
        child: Row(
          children: [
            Hero(
              tag: heroTag,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: EventArt(event: event),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    event.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: context.ev.muted),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      RatingChip(rating: event.rating),
                      if (event.almostFull) ...[
                        const SizedBox(width: 8),
                        const StatusBadge(
                          label: 'Bientôt complet',
                          icon: Icons.bolt_rounded,
                          color: AppColors.secondary,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

/// Squelette d'une [EventListTile] pendant le chargement.
class EventTileSkeleton extends StatelessWidget {
  const EventTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.ev.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.ev.border),
        ),
        child: const Row(
          children: [
            SkeletonBox(width: 64, height: 64),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 150, height: 14),
                  SizedBox(height: 8),
                  SkeletonBox(width: 200, height: 10),
                  SizedBox(height: 8),
                  SkeletonBox(width: 50, height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
