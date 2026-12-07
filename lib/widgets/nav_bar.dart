import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';
import 'animations.dart';

class _NavItem {
  const _NavItem(this.label, this.icon, this.activeIcon);
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

const _items = [
  _NavItem('Accueil', Icons.home_outlined, Icons.home_rounded),
  _NavItem('Explorer', Icons.search_rounded, Icons.search_rounded),
  _NavItem('Favoris', Icons.favorite_border_rounded, Icons.favorite_rounded),
  _NavItem(
    'Mes billets',
    Icons.confirmation_number_outlined,
    Icons.confirmation_number_rounded,
  ),
  _NavItem('Profil', Icons.person_outline_rounded, Icons.person_rounded),
];

/// Barre de navigation à 5 onglets avec indicateur glissant, icône qui
/// rebondit et badge de billets.
class EventlyNavBar extends StatelessWidget {
  const EventlyNavBar({
    super.key,
    required this.index,
    required this.onChanged,
    this.ticketCount = 0,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final int ticketCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.ev.surface,
        border: Border(top: BorderSide(color: context.ev.border)),
        boxShadow: [
          BoxShadow(
            color: context.ev.shadow,
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Stack(
            children: [
              AnimatedAlign(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutBack,
                alignment: Alignment(-1 + 2 * index / (_items.length - 1), -1),
                child: FractionallySizedBox(
                  widthFactor: 1 / _items.length,
                  child: Center(
                    child: Container(
                      width: 26,
                      height: 3,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < _items.length; i++)
                    Expanded(
                      child: _NavButton(
                        item: _items[i],
                        selected: i == index,
                        badge: i == 3 ? ticketCount : 0,
                        onTap: () {
                          if (i != index) HapticFeedback.selectionClick();
                          onChanged(i);
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.badge,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : context.ev.muted;
    return InkResponse(
      onTap: onTap,
      radius: 36,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BounceOnActive(
            active: selected,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  selected ? item.activeIcon : item.icon,
                  size: 24,
                  color: color,
                ),
                if (badge > 0)
                  Positioned(
                    right: -8,
                    top: -4,
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey(badge),
                      tween: Tween(begin: 0.4, end: 1),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.elasticOut,
                      builder: (context, t, child) =>
                          Transform.scale(scale: t, child: child),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$badge',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 250),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              color: color,
            ),
            child: Text(item.label),
          ),
        ],
      ),
    );
  }
}
