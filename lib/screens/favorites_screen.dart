import 'package:flutter/material.dart';

import '../core/actions.dart';
import '../core/app_colors.dart';
import '../core/routes.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import '../widgets/event_cards.dart';
import '../widgets/heart_button.dart';
import '../widgets/toast.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final favs = kEvents.where((e) => app.isFavorite(e.id)).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Reveal(
              child: Text(
                'Favoris',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: favs.isEmpty
                  ? EmptyState(
                      key: const ValueKey('empty'),
                      icon: Icons.favorite_border_rounded,
                      title: 'Aucun favori',
                      message:
                          'Appuyez sur le cœur d\'un événement pour le retrouver ici.',
                      actionLabel: 'Explorer',
                      onAction: () => ShellScope.maybeOf(context)?.goToTab(1),
                    )
                  : ListView.separated(
                      key: const ValueKey('list'),
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: favs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final e = favs[i];
                        final tag = 'fav-${e.id}';
                        return Reveal(
                          delay: stagger(i, stepMs: 60),
                          child: Dismissible(
                            key: ValueKey('fav-dismiss-${e.id}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(
                                  alpha: 0.15,
                                ),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppColors.primary,
                                size: 28,
                              ),
                            ),
                            onDismissed: (_) {
                              app.toggleFavorite(e.id);
                              AppToast.show(
                                context,
                                ToastType.info,
                                'Retiré des favoris',
                                message: e.title,
                              );
                            },
                            child: EventListTile(
                              event: e,
                              heroTag: tag,
                              onTap: () => openEvent(context, e, tag),
                              trailing: HeartButton(
                                active: true,
                                onPressed: (c) =>
                                    toggleFavoriteWithFx(context, e, origin: c),
                              ),
                            ),
                          ),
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
