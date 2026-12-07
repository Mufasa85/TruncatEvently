import 'package:flutter/material.dart';

/// Catégorie d'événement (écran « Catégories » + filtres).
class EventCategory {
  const EventCategory(this.id, this.label, this.icon, this.color);

  final String id;
  final String label;
  final IconData icon;
  final Color color;
}

const List<EventCategory> kCategories = [
  EventCategory(
    'concert',
    'Concerts',
    Icons.music_note_rounded,
    Color(0xFFE11D48),
  ),
  EventCategory(
    'conference',
    'Conférences',
    Icons.calendar_month_rounded,
    Color(0xFFF97316),
  ),
  EventCategory(
    'spectacle',
    'Spectacles',
    Icons.theater_comedy_rounded,
    Color(0xFFFACC15),
  ),
  EventCategory(
    'gaming',
    'Gaming',
    Icons.sports_esports_rounded,
    Color(0xFF8B5CF6),
  ),
  EventCategory(
    'sport',
    'Sports',
    Icons.directions_run_rounded,
    Color(0xFFEF4444),
  ),
  EventCategory('culture', 'Culture', Icons.palette_rounded, Color(0xFFFB923C)),
  EventCategory(
    'food',
    'Gastronomie',
    Icons.restaurant_rounded,
    Color(0xFFFACC15),
  ),
  EventCategory('sortie', 'Sorties', Icons.groups_rounded, Color(0xFFF43F5E)),
  EventCategory('autre', 'Autres', Icons.star_rounded, Color(0xFF8B5CF6)),
];

EventCategory categoryById(String id) =>
    kCategories.firstWhere((c) => c.id == id, orElse: () => kCategories.last);

/// Style visuel utilisé pour générer l'illustration d'un événement
/// quand aucune photo n'est fournie.
enum ArtStyle { stage, crowd, mic, pitch, tech, gallery, food, game }

class EventItem {
  const EventItem({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.day,
    required this.month,
    required this.dateLabel,
    required this.time,
    required this.venue,
    required this.city,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.description,
    required this.art,
    required this.colors,
    this.dateRange,
    this.remaining,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String categoryId;
  final int day;
  final String month; // « Nov »
  final String dateLabel; // « Sam. 15 Nov »
  final String? dateRange; // « 12 - 16 Nov »
  final String time; // « 18:00 »
  final String venue;
  final String city;
  final double rating;
  final String reviews; // « 12k avis »
  final double price; // 0 = gratuit
  final String description;
  final ArtStyle art;
  final List<Color> colors;

  /// Places restantes (affiche « Bientôt complet » si faible).
  final int? remaining;

  /// URL optionnelle d'une vraie photo (remplace l'illustration générée).
  final String? imageUrl;

  bool get isFree => price == 0;
  bool get almostFull => remaining != null && remaining! <= 50;
  String get priceLabel => isFree ? 'Gratuit' : '\$${price.toStringAsFixed(0)}';
  String get subtitle => '${dateRange ?? dateLabel} • $venue';
}

final List<EventItem> kEvents = [
  const EventItem(
    id: 'afro-music-fest',
    title: 'Concert Afro Music Fest',
    categoryId: 'concert',
    day: 15,
    month: 'Nov',
    dateLabel: 'Sam. 15 Nov',
    time: '18:00',
    venue: 'Stade des Martyrs',
    city: 'Kinshasa',
    rating: 4.8,
    reviews: '12k avis',
    price: 20,
    remaining: 38,
    description:
        'Un concert exceptionnel avec les plus grands artistes africains. '
        'Préparez-vous pour une soirée inoubliable !',
    art: ArtStyle.stage,
    colors: [Color(0xFF7C3AED), Color(0xFFE11D48), Color(0xFFF97316)],
  ),
  const EventItem(
    id: 'afrobeat',
    title: 'Concert Afrobeat',
    categoryId: 'concert',
    day: 15,
    month: 'Nov',
    dateLabel: 'Sam. 15 Nov',
    time: '20:00',
    venue: 'Stade des Martyrs',
    city: 'Kinshasa',
    rating: 4.8,
    reviews: '8k avis',
    price: 15,
    description: 'Une nuit de rythmes afrobeat avec des DJ et artistes live.',
    art: ArtStyle.mic,
    colors: [Color(0xFFF97316), Color(0xFFE11D48), Color(0xFF7C2D12)],
  ),
  const EventItem(
    id: 'conference-ia',
    title: 'Conférence IA',
    categoryId: 'conference',
    day: 20,
    month: 'Nov',
    dateLabel: 'Jeu. 20 Nov',
    time: '09:00',
    venue: 'Palais du Peuple',
    city: 'Kinshasa',
    rating: 4.7,
    reviews: '2k avis',
    price: 10,
    description:
        "Intelligence artificielle, startups et innovation : une journée "
        "d'échanges avec les meilleurs experts du continent.",
    art: ArtStyle.tech,
    colors: [Color(0xFF2563EB), Color(0xFF7C3AED), Color(0xFF0EA5E9)],
  ),
  const EventItem(
    id: 'festival-des-arts',
    title: 'Festival des Arts',
    categoryId: 'culture',
    day: 12,
    month: 'Nov',
    dateLabel: 'Mer. 12 Nov',
    dateRange: '12 - 16 Nov',
    time: '10:00',
    venue: 'Kinshasa',
    city: 'Kinshasa',
    rating: 4.7,
    reviews: '3k avis',
    price: 0,
    description:
        "Cinq jours d'expositions, de danse et de performances "
        "dans toute la ville.",
    art: ArtStyle.crowd,
    colors: [Color(0xFFF97316), Color(0xFFFACC15), Color(0xFFB45309)],
  ),
  const EventItem(
    id: 'stand-up-comedy',
    title: 'Stand-up Comedy',
    categoryId: 'spectacle',
    day: 14,
    month: 'Nov',
    dateLabel: 'Ven. 14 Nov',
    time: '19:30',
    venue: 'Palais du Peuple',
    city: 'Kinshasa',
    rating: 4.6,
    reviews: '1k avis',
    price: 8,
    remaining: 120,
    description:
        "Les meilleurs humoristes de la scène locale réunis le temps d'une soirée.",
    art: ArtStyle.mic,
    colors: [Color(0xFF8B5CF6), Color(0xFFEC4899), Color(0xFF4C1D95)],
  ),
  const EventItem(
    id: 'match-de-foot',
    title: 'Match de Foot',
    categoryId: 'sport',
    day: 18,
    month: 'Nov',
    dateLabel: 'Lun. 18 Nov',
    time: '16:00',
    venue: 'Stade des Martyrs',
    city: 'Kinshasa',
    rating: 4.8,
    reviews: '5k avis',
    price: 5,
    description: 'Un grand derby sous les projecteurs : ambiance garantie.',
    art: ArtStyle.pitch,
    colors: [Color(0xFF16A34A), Color(0xFF166534), Color(0xFFFACC15)],
  ),
  const EventItem(
    id: 'gaming-arena',
    title: 'Gaming Arena',
    categoryId: 'gaming',
    day: 22,
    month: 'Nov',
    dateLabel: 'Sam. 22 Nov',
    time: '14:00',
    venue: 'Halle de la Gombe',
    city: 'Kinshasa',
    rating: 4.5,
    reviews: '900 avis',
    price: 7,
    description:
        'Tournois e-sport, démos et animations pour toute la communauté.',
    art: ArtStyle.game,
    colors: [Color(0xFF8B5CF6), Color(0xFF2563EB), Color(0xFFE11D48)],
  ),
  const EventItem(
    id: 'food-festival',
    title: 'Food Festival',
    categoryId: 'food',
    day: 23,
    month: 'Nov',
    dateLabel: 'Dim. 23 Nov',
    time: '11:00',
    venue: 'Jardin Botanique',
    city: 'Kinshasa',
    rating: 4.6,
    reviews: '1k avis',
    price: 0,
    description:
        "Saveurs d'ici et d'ailleurs : street-food, chefs et dégustations.",
    art: ArtStyle.food,
    colors: [Color(0xFFFACC15), Color(0xFFF97316), Color(0xFFDC2626)],
  ),
];

/// Billet acheté.
class Ticket {
  Ticket({required this.event, required this.code, this.validated = true});

  final EventItem event;
  final String code;
  final bool validated;
}

class UserProfile {
  const UserProfile({required this.name, required this.email});
  final String name;
  final String email;
}
