import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/confetti.dart';
import '../widgets/toast.dart';

/// Bascule un favori avec toutes les micro-interactions associées :
/// toast, confettis légers (quand on ajoute) — la vibration et l'animation du
/// cœur sont gérées par `HeartButton`.
void toggleFavoriteWithFx(
  BuildContext context,
  EventItem event, {
  Offset? origin,
}) {
  final app = AppScope.of(context);
  final added = app.toggleFavorite(event.id);
  if (added) {
    Celebrate.confetti(context, origin: origin);
    AppToast.show(
      context,
      ToastType.success,
      '❤️ Ajouté aux favoris',
      message: event.title,
    );
  } else {
    AppToast.show(
      context,
      ToastType.info,
      'Retiré des favoris',
      message: event.title,
    );
  }
}
