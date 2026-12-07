import 'package:flutter/material.dart';

import '../core/routes.dart';
import '../data/app_state.dart';
import '../widgets/nav_bar.dart';
import 'explore_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'tickets_screen.dart';

/// Coque principale : 5 onglets avec transition en fondu.
/// Chaque onglet n'est construit qu'à sa première visite, ce qui rejoue
/// l'animation d'entrée de l'écran à ce moment-là.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  final Set<int> _visited = {0};

  void _go(int i) {
    if (i == _index) return;
    setState(() {
      _index = i;
      _visited.add(i);
    });
  }

  Widget _build(int i) {
    switch (i) {
      case 0:
        return const HomeScreen();
      case 1:
        return const ExploreScreen();
      case 2:
        return const FavoritesScreen();
      case 3:
        return const TicketsScreen();
      default:
        return const ProfileScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return ShellScope(
      goToTab: _go,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < 5; i++)
              _visited.contains(i)
                  ? _TabTransition(visible: i == _index, child: _build(i))
                  : const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: EventlyNavBar(
          index: _index,
          onChanged: _go,
          ticketCount: app.tickets.length,
        ),
      ),
    );
  }
}

class _TabTransition extends StatelessWidget {
  const _TabTransition({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOut,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 0.015),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
        child: child,
      ),
    );
  }
}
