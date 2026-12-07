import 'package:flutter/material.dart';

import '../data/models.dart';
import '../screens/event_detail_screen.dart';

/// Transition « fade + léger scale/slide » utilisée pour toute la navigation.
Route<T> fadeScaleRoute<T>(
  Widget page, {
  Duration duration = const Duration(milliseconds: 450),
}) {
  return PageRouteBuilder<T>(
    transitionDuration: duration,
    reverseTransitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Transition « slide up » (écrans secondaires : catégories...).
Route<T> slideUpRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Permet aux écrans enfants de changer d'onglet dans le shell principal.
class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.goToTab, required super.child});

  final void Function(int index) goToTab;

  static ShellScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellScope>();

  @override
  bool updateShouldNotify(ShellScope old) => false;
}

/// Ouvre le détail d'un événement avec une transition Hero.
/// [heroTag] doit être unique dans l'écran source.
Future<void> openEvent(
  BuildContext context,
  EventItem event,
  String heroTag,
) async {
  final shell = ShellScope.maybeOf(context);
  final result = await Navigator.of(context).push<String>(
    fadeScaleRoute(EventDetailScreen(event: event, heroTag: heroTag)),
  );
  if (result == 'tickets') shell?.goToTab(3);
}
