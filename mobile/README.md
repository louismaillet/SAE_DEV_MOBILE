# Application Mobile Flutter - SAE Flight Management

Application mobile pour la recherche de vols.

## Démarrage

### Installation
```bash
cd mobile

# Télécharger les dépendances
flutter pub get

# Lancer l'app
flutter run
```

### Par plateforme
```bash
# Android
flutter run -d android

# Web
flutter run -d chrome
```

---

## Fonctionnalités

### Recherche & Découverte
- Recherche avancée de vols (origine, destination, dates)
- Historique de recherches sauvegardé localement
- Résultats avec pagination
- Carte interactive des aéroports

### Gestion des favories
- Marquer les itinéraires préférés
- Accès rapide aux vols sauvegardés
- Synchronisation avec le backend

### Préférences utilisateur
- Personnalisation de l'interface
- Mémorisation des préférences (local storage)
- Thème sombre/clair

### Carte Interactive
- Visualisation des aéroports
- Localisation en temps réel
- Détails aéroport au clic

---

## Architecture & Structure

```
lib/
├── main.dart                      # Point d'entrée
├── model/                         # Modèles de données
│   ├── bookmarked_itinerary.dart
│   └── recent_search.dart
├── repository/                    # Accès aux données
│   ├── bookmark_repository.dart
│   ├── recent_search_repository.dart
│   └── settingsRepository.dart
├── viewmodel/                     # State management
│   ├── bookmark_view_model.dart
│   ├── recent_search_view_model.dart
│   └── settingsVewModel.dart
└── UI/                            # Interface utilisateur
    ├── home_page.dart
    ├── search_page.dart
    ├── airports_map.dart
    ├── itinerary_detail.dart
    ├── bookmarks.dart
    ├── settings.dart
    ├── mytheme.dart
    └── widgets/
```

## Ressources

- [Documentation Flutter](https://flutter.dev)
- [Dart Language](https://dart.dev)
- [Flutter Widgets](https://api.flutter.dev)
