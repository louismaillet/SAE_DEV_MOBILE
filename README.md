# SAE 4.01a — Développement d'une application Mobile

**Groupe 22**

| Membre            | Rôle        |
| ----------------- | ------------ |
| Yassine El Azhar  | Lead         |
| Louis Maillet     | Développeur |
| Yassine Belaarous | Développeur |

---

## Vue d'ensemble

Notre application permet de gérer et rechercher des vols aériens via une interface mobile complète avec backend API et interface web SPA.

## Architecture globale

```
SAE_DEV_MOBILE/
├── api/                     # Backend Flask-RESTX
├── mobile/                  # Application Flutter
└── web/                     # Interface web simple
```

---

## Démarrage rapide

### Backend API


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

API sur **http://localhost:5000** avec docs Swagger

### Application Mobile

```bash
cd mobile
flutter pub get
flutter run
```

### Interface Web

```bash
cd web
npm run dev
```

Web sur **http://localhost:8000**

---

## Documentation

* [Guide API](api/README.md) - Endpoints, modèles, authentification
* [Guide Mobile](mobile/README.md) - Architecture Flutter, guide dev
* [Guide Web](web/README.md) - Structure et dépendances

-
