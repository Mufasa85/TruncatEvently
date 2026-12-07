import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apk_truncatevent/core/app_theme.dart';
import 'package:apk_truncatevent/data/app_state.dart';
import 'package:apk_truncatevent/data/models.dart';

void main() {
  test('Les deux thèmes exposent les couleurs Evently', () {
    final dark = AppTheme.dark;
    final light = AppTheme.light;
    expect(dark.brightness, Brightness.dark);
    expect(light.brightness, Brightness.light);
    expect(dark.scaffoldBackgroundColor, const Color(0xFF111827));
    expect(dark.colorScheme.primary, const Color(0xFFE11D48));
    expect(dark.extension<EventlyColors>(), isNotNull);
    expect(light.extension<EventlyColors>(), isNotNull);
  });

  test('Favoris : ajout puis retrait', () {
    final app = AppState();
    final id = kEvents.first.id;
    final before = app.isFavorite(id);
    app.toggleFavorite(id);
    expect(app.isFavorite(id), !before);
    app.toggleFavorite(id);
    expect(app.isFavorite(id), before);
  });

  test('Filtre de catégorie', () {
    final app = AppState();
    app.selectCategory('concert');
    expect(app.filteredEvents.every((e) => e.categoryId == 'concert'), isTrue);
    app.selectCategory('concert'); // désélection
    expect(app.filteredEvents.length, kEvents.length);
  });
}
