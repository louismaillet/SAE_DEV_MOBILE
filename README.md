# SAE 4.01a — Développement d'une application Mobile 


**Groupe 22**

| Membre | Rôle |
|--------|------|
| Yassine El Azhar | Lead 👑 |
| Louis Maillet | Développeur |
| Yassine Belaarous | Développeur |

---


## Vue d'ensemble

Notre application permet de gérer et rechercher des vols aériens via une interface mobile.

- **Backend API** : Une API REST construite avec Flask-RESTX et SQLAlchemy
- **Application Mobile** : Une interface Flutter pour consulter et gérer les réservations
- **Interface Web** : Une application web pour les opérations administratives

### Fonctionnalités principales

✅ Gestion complète des **compagnies aériennes** (CRUD)  
✅ Gestion des **aéroports** avec géolocalisation  
✅ Gestion des **vols** avec horaires et terminaux  
✅ Recherche avancée de vols  
✅ Système de **signets** pour les itinéraires préférés  
✅ Historique des **recherches récentes**  
✅ Carte interactive des aéroports  
✅ Personnalisation des préférences utilisateur  
✅ API CORS activée pour l'intégration multi-domaine  

---

## Architecture

```
SAE_DEV_MOBILE/
├── api/                     # Backend Flask-RESTX
│   ├── app/                 # Application principale
│   │   ├── models.py        # Modèles SQLAlchemy
│   │   ├── extensions.py    # Configuration extensions
│   │   ├── main.py          # Point d'entrée
│   │   ├── seed.py          # Données de test
│   │   └── api/             # Endpoints API
│   ├── tests/               # Suite de tests
│   └── pyproject.toml       # Dépendances Python
│
├── mobile/                  # Application Flutter
│   ├── lib/                 # Code source Dart
│   │   ├── main.dart        # Point d'entrée
│   │   ├── model/           # Modèles de données
│   │   ├── repository/      # Gestion des données
│   │   ├── viewmodel/       # State management
│   │   └── UI/              # Interface utilisateur
│   ├── api/client/          # Client API généré
│   ├── android/             # Configuration Android
│   ├── ios/                 # Configuration iOS
│   ├── web/                 # Build web
│   └── pubspec.yaml         # Dépendances Dart
│
└── web/                     # Interface web simple
```

---

## Démarrage rapide

#### Api Backend

```bash
# Cloner le projet
cd SAE_DEV_MOBILE/api

# Installer les dépendances Python
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
#peupler la base de données avec des données de test
flask seed
# Démarrer le serveur
flask run
```

L'API est disponible sur **`http://localhost:5000`**  

#### Application Mobile

```bash
cd SAE_DEV_MOBILE/mobile

# Obtenir les dépendances
flutter pub get

# Lancer l'application
flutter run

# Ou pour une plateforme spécifique
flutter run -d android    # Android
flutter run -d chrome     # Web
```

#### Interface Web SPA

```bash
cd SAE_DEV_MOBILE/web

npm run dev
```

Accédez au web sur **`http://localhost:8000`**

---

## API

### Vue d'ensemble

L'API est construite avec **Flask-RESTX** et offre une documentation Swagger interactive.

#### Base URL
```
http://localhost:5000
```

#### Modèles de données

##### 1. Compagnies aériennes (Airlines)
```json
{
  "id": 1,
  "name": "Air France",
  "icao": "AFR"
}
```

##### 2. Aéroports (Airports)
```json
{
  "id": 1,
  "name": "Charles de Gaulle",
  "city": "Paris",
  "country": "France",
  "iata": "CDG",
  "latitude": 49.009722,
  "longitude": 2.547778
}
```

##### 3. Vols (Flights)
```json
{
  "airline_id": 1,
  "number": "AF123",
  "departure_at": "2026-03-30T10:00:00",
  "departure_airport_id": 1,
  "departure_terminal": "2A",
  "arrival_airport_id": 2,
  "arrival_terminal": "1",
  "scheduled_arrival_at": "2026-03-30T13:00:00"
}
```

### Endpoints

#### Compagnies aériennes
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| `GET` | `/airlines/` | Lister toutes les compagnies |
| `POST` | `/airlines/` | Créer une compagnie |
| `GET` | `/airlines/<id>` | Récupérer une compagnie |
| `PUT` | `/airlines/<id>` | Modifier une compagnie |
| `DELETE` | `/airlines/<id>` | Supprimer une compagnie |

#### Aéroports
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| `GET` | `/airports/` | Lister tous les aéroports |
| `POST` | `/airports/` | Créer un aéroport |
| `GET` | `/airports/<id>` | Récupérer un aéroport |
| `PUT` | `/airports/<id>` | Modifier un aéroport |
| `DELETE` | `/airports/<id>` | Supprimer un aéroport |

#### Vols
| Méthode | Endpoint | Description |
|---------|----------|-------------|
| `GET` | `/flights/` | Lister tous les vols (avec pagination) |
| `POST` | `/flights/` | Créer un vol |
| `GET` | `/flights/<airline_id>/<number>/<departure_at>` | Récupérer un vol |
| `PUT` | `/flights/<airline_id>/<number>/<departure_at>` | Modifier un vol |
| `DELETE` | `/flights/<airline_id>/<number>/<departure_at>` | Supprimer un vol |

### Paramètres de requête

#### Pagination
```bash
GET /flights/?page=1&per_page=20
```

Réponse:
```json
{
  "items": [...],
  "has_next": true,
  "has_prev": false,
  "pages": 5,
  "total": 100
}
```

#### Format des dates
Les dates doivent être au format **ISO 8601** :
```
2026-03-30T10:00:00
2026-03-30T10:00:00+00:00
```

### Exemples cURL

```bash
# Lister les compagnies
curl http://localhost:5000/airlines/

# Créer une compagnie
curl -X POST http://localhost:5000/airlines/ \
  -H "Content-Type: application/json" \
  -d '{"name": "My Airline", "icao": "MYA"}'

# Rechercher un vol
curl "http://localhost:5000/flights/?page=1&per_page=10"
```

---

## Application Mobile

### Architecture

L'application mobile suit le pattern MVVM avec Provider pour la gestion d'état.

```
lib/
├── model/                  # Classes de données
│   ├── bookmarked_itinerary.dart
│   └── recent_search.dart
├── repository/             # Couche data
│   ├── bookmark_repository.dart
│   ├── recent_search_repository.dart
│   └── settingsRepository.dart
├── viewmodel/              # Logique métier
│   ├── bookmark_view_model.dart
│   ├── recent_search_view_model.dart
│   └── settingsVewModel.dart
└── UI/                     # Interface utilisateur
    ├── home_page.dart
    ├── search_page.dart
    ├── bookmarks.dart
    ├── itinerary_detail.dart
    ├── airports_map.dart
    ├── settings.dart
    ├── mytheme.dart
    └── widgets/
```

### Fonctionnalités

#### Page d'accueil
- Recherche rapide de vols
- Suggérations de dernières recherches
- Accès aux sections principales

#### Recherche avancée
- Filtrage par aéroports de départ/arrivée
- Filtrage par dates
- Résultats en temps réel

#### Carte interactive
- Affichage géographique des aéroports
- Affichage des détails au clic

#### Favoris et Historique
- Sauvegarde des itinéraires préférés
- Gestion locale avec SharedPreferences
- Accès rapide


## Tests

### Backend

```bash
cd SAE_DEV_MOBILE/api

# Installer les dépendances de test
uv pip install pytest-cov

# Tests unitaires
pytest tests/


# Code coverage
pytest --cov=app tests/
```

## Documentation

### Backend
- [SQLAlchemy ORM](https://docs.sqlalchemy.org/)
- [Flask-RESTX Guide](https://flask-restx.readthedocs.io/)

### Mobile
- [Documentation Flutter](https://docs.flutter.dev/)
- [Provider package](https://pub.dev/packages/provider)
- [GoRouter navigation](https://pub.dev/packages/go_router)
