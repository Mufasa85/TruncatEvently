import 'dart:math';

import 'package:flutter/material.dart';

import 'models.dart';

/// État global minimal (sans dépendance externe) : favoris, billets,
/// catégorie sélectionnée et profil. À remplacer par tes vraies données /
/// ton state management (Provider, Riverpod, Bloc...) quand tu seras prêt.
class AppState extends ChangeNotifier {
  final Set<String> _favorites = {
    'festival-des-arts',
    'stand-up-comedy',
    'afro-music-fest',
  };
  final List<Ticket> _tickets = [];
  String? _selectedCategory; // null = tout
  UserProfile user = const UserProfile(
    name: 'Randy M.',
    email: 'randy@example.com',
  );
  bool loggedIn = false;

  Set<String> get favorites => _favorites;
  List<Ticket> get tickets => List.unmodifiable(_tickets);
  String? get selectedCategory => _selectedCategory;

  bool isFavorite(String id) => _favorites.contains(id);
  bool hasTicket(String eventId) => _tickets.any((t) => t.event.id == eventId);

  bool get isFirstReservation => _tickets.isEmpty;

  /// Retourne `true` si l'événement est désormais en favori.
  bool toggleFavorite(String id) {
    final added = _favorites.add(id);
    if (!added) _favorites.remove(id);
    notifyListeners();
    return added;
  }

  Future<Ticket> buyTicket(EventItem e) async {
    // Simule un appel réseau (remplace par ton API de paiement).
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    final rnd = Random();
    final code =
        'EV${e.id.hashCode.abs() % 10000}-${rnd.nextInt(90000) + 10000}';
    final t = Ticket(event: e, code: code);
    _tickets.insert(0, t);
    notifyListeners();
    return t;
  }

  void selectCategory(String? id) {
    _selectedCategory = _selectedCategory == id ? null : id;
    notifyListeners();
  }

  void signIn() {
    loggedIn = true;
    notifyListeners();
  }

  void signOut() {
    loggedIn = false;
    notifyListeners();
  }

  List<EventItem> get filteredEvents => _selectedCategory == null
      ? kEvents
      : kEvents.where((e) => e.categoryId == _selectedCategory).toList();
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope introuvable dans l\'arbre de widgets');
    return scope!.notifier!;
  }
}
