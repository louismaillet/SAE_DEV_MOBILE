# Backend API - SAE Flight Management

API RESTx pour la gestion des compagnies aériennes, aéroports et vols.

## Arborésance

```
app
├── api
│   ├── airlines.py
│   ├── airports.py
│   ├── custom_fields.py
│   ├── flights
│   │   ├── __init__.py
│   │   └── search.py
│   ├── __init__.py
│   └── pagination.py
├── extensions.
├── __init__.py
├── main.py
├── models.py
└── seed.py
```

## Démarrage

### Installation

#### Avec uv (Recommandé)

```bash
# Installer les dépendances avec uv
uv sync

# Activation de l'environnement virtuel
source .venv/bin/activate
```

#### Avec pip

```bash
# Créer l'environnement virtuel
python -m venv venv
source venv/bin/activate

# Installer les dépendances
pip install -e .
```

### Configuration

```bash
# Initialiser la base de données et charger les données demo
flask seed

# Démarrer le serveur
flask run
```

L'API sera disponible sur `http://localhost:5000`

## Modèles de données

### Airlines (Compagnies aériennes)

```json
{
  "id": 1,
  "name": "Air France",
  "icao": "AFR"
}
```

### Airports (Aéroports)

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

### Flights (Vols)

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

### Airlines

| Méthode | Endpoint           | Description     |
| -------- | ------------------ | --------------- |
| GET      | `/airlines/`     | Lister toutes   |
| POST     | `/airlines/`     | Créer          |
| GET      | `/airlines/<id>` | Récupérer une |
| PUT      | `/airlines/<id>` | Modifier        |
| DELETE   | `/airlines/<id>` | Supprimer       |

### Airports

| Méthode | Endpoint           | Description     |
| -------- | ------------------ | --------------- |
| GET      | `/airports/`     | Lister toutes   |
| POST     | `/airports/`     | Créer          |
| GET      | `/airports/<id>` | Récupérer une |
| PUT      | `/airports/<id>` | Modifier        |
| DELETE   | `/airports/<id>` | Supprimer       |

### Flights

| Méthode | Endpoint          | Description              |
| -------- | ----------------- | ------------------------ |
| GET      | `/flights/`     | Lister tous (pagination) |
| POST     | `/flights/`     | Créer                   |
| GET      | `/flights/<id>` | Récupérer              |
| PUT      | `/flights/<id>` | Modifier                 |
| DELETE   | `/flights/<id>` | Supprimer                |

---

## Tests

```bash
# Lancer tous les tests
pytest

# Tests spécifiques
pytest tests/test_flights.py

# Avec couverture
pytest --cov=app tests/
```

---

## Format des dates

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

### Backend

- [SQLAlchemy ORM](https://docs.sqlalchemy.org/)
- [Flask-RESTX Guide](https://flask-restx.readthedocs.io/)
