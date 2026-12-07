import 'package:flutter/material.dart';

import '../core/actions.dart';
import '../core/app_colors.dart';
import '../core/app_theme.dart';
import '../core/routes.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import '../widgets/event_art.dart';
import '../widgets/event_cards.dart';
import '../widgets/heart_button.dart';
import '../widgets/primary_button.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _filters = ['Tous', 'À venir', 'Ce week-end', 'Gratuit'];
  int _filter = 0;
  bool _searching = false;
  bool _loading = true;
  String _query = '';
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<EventItem> _apply(List<EventItem> base) {
    var list = base;
    switch (_filter) {
      case 1:
        list = [...list]..sort((a, b) => a.day.compareTo(b.day));
      case 2:
        list = list
            .where(
              (e) =>
                  e.dateLabel.startsWith('Sam') ||
                  e.dateLabel.startsWith('Dim'),
            )
            .toList();
      case 3:
        list = list.where((e) => e.isFree).toList();
    }
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list
          .where(
            (e) =>
                e.title.toLowerCase().contains(q) ||
                e.venue.toLowerCase().contains(q),
          )
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final events = _apply(app.filteredEvents);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (c, a) => FadeTransition(
                      opacity: a,
                      child: SizeTransition(
                        sizeFactor: a,
                        axis: Axis.horizontal,
                        child: c,
                      ),
                    ),
                    child: _searching
                        ? TextField(
                            key: const ValueKey('field'),
                            controller: _searchCtrl,
                            autofocus: true,
                            cursorColor: AppColors.primary,
                            onChanged: (v) => setState(() => _query = v),
                            decoration: InputDecoration(
                              hintText: 'Rechercher un événement...',
                              hintStyle: TextStyle(color: context.ev.muted),
                              filled: true,
                              fillColor: context.ev.surfaceHigh,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          )
                        : const Align(
                            key: ValueKey('title'),
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Explorer',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    _searching = !_searching;
                    if (!_searching) {
                      _query = '';
                      _searchCtrl.clear();
                    }
                  }),
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (c, a) => RotationTransition(
                      turns: Tween(begin: 0.75, end: 1.0).animate(a),
                      child: FadeTransition(opacity: a, child: c),
                    ),
                    child: Icon(
                      _searching ? Icons.close_rounded : Icons.search_rounded,
                      key: ValueKey(_searching),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) => Reveal(
                delay: stagger(i, stepMs: 60),
                offset: const Offset(20, 0),
                child: FilterPill(
                  label: _filters[i],
                  selected: _filter == i,
                  onTap: () => setState(() => _filter = i),
                ),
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
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final c = kCategories[i];
                return CategoryChip(
                  category: c,
                  selected: app.selectedCategory == c.id,
                  onTap: () => app.selectCategory(c.id),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: _loading
                  ? ListView.separated(
                      key: const ValueKey('skeleton'),
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                      itemCount: 5,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, __) => const EventTileSkeleton(),
                    )
                  : events.isEmpty
                  ? const EmptyState(
                      key: ValueKey('empty'),
                      icon: Icons.search_off_rounded,
                      title: 'Aucun résultat',
                      message:
                          'Essayez un autre filtre ou une autre catégorie.',
                    )
                  : ListView.separated(
                      key: ValueKey('$_filter-${app.selectedCategory}-$_query'),
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                      itemCount: events.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final e = events[i];
                        return Reveal(
                          delay: stagger(i, stepMs: 60),
                          child: _SwipeTile(event: e),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte swipeable : glisser vers la droite = favori. Appui long = aperçu.
class _SwipeTile extends StatelessWidget {
  const _SwipeTile({required this.event});
  final EventItem event;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final tag = 'explore-${event.id}';
    return Dismissible(
      key: ValueKey('swipe-${event.id}'),
      direction: DismissDirection.startToEnd,
      dismissThresholds: const {DismissDirection.startToEnd: 0.3},
      confirmDismiss: (_) async {
        toggleFavoriteWithFx(context, event);
        return false; // la carte revient, on ne la supprime pas
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(
          app.isFavorite(event.id)
              ? Icons.heart_broken_rounded
              : Icons.favorite_rounded,
          color: AppColors.primary,
          size: 28,
        ),
      ),
      child: EventListTile(
        event: event,
        heroTag: tag,
        onTap: () => openEvent(context, event, tag),
        onLongPress: () => _peek(context),
        trailing: HeartButton(
          active: app.isFavorite(event.id),
          onPressed: (c) => toggleFavoriteWithFx(context, event, origin: c),
        ),
      ),
    );
  }

  void _peek(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        margin: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.ev.surface,
          borderRadius: BorderRadius.circular(26),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 150,
              width: double.infinity,
              child: EventArt(event: event),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${event.dateLabel} • ${event.time} • ${event.venue}',
                    style: TextStyle(color: context.ev.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    event.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(height: 1.4, fontSize: 13.5),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Voir les détails',
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      openEvent(context, event, 'explore-${event.id}');
                    },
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
