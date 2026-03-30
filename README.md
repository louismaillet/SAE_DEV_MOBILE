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

```bash
cd api
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
flask seed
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
