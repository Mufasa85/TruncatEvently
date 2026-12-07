# Evently

Application Flutter événementielle : **Découvrez. Participez. Profitez.**

## Lancer le projet

```bash
flutter pub get
flutter run
```

## Thèmes

Clair et sombre, avec bascule **automatique selon le système** par défaut.
L'utilisateur peut forcer un thème dans *Profil → Paramètres* (choix mémorisé).

## Structure de `lib/`

```
lib/
├── main.dart                 # point d'entrée, MaterialApp, thèmes
├── core/                     # couleurs, thèmes, routes, actions partagées
├── data/                     # modèles, données d'exemple, état global
├── widgets/                  # animations, cartes, carrousel, toasts, confettis...
└── screens/                  # splash, onboarding, connexion, accueil, explorer...
```

## Brancher tes vraies données

- Événements : `lib/data/models.dart` (`kEvents`). Renseigne `imageUrl` pour afficher
  une vraie photo ; sans URL, une affiche animée est générée aux couleurs de l'événement.
- Achat / connexion : `AppState.buyTicket` et `LoginScreen._submit` simulent un appel réseau.
