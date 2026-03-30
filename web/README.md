# Web - Interface SAE Flight Management

Interface web SPA pour la recherche et gestion de vols aériens.

## Démarrage

### Installation

```bash
cd web

# Installer les dépendances
pnpm install
# ou
npm install
```

### Développement

```bash
pnpm dev
# ou
npm run dev
```

L'application sera disponible sur `http://localhost:5173`

## Structure du projet

```
src/
├── main.ts                    # Point d'entrée
├── App.vue                    # Composant racine
├── router/                    # Configuration du routage Vue Router
│   └── index.ts
├── pages/                     # Pages de l'application
│   ├── Home.vue
│   ├── Flights.vue
│   ├── Airlines.vue
│   ├── Airports.vue
│   └── ...
├── components/                # Composants réutilisables
│   ├── FlightCard.vue
│   ├── SearchForm.vue
│   ├── Navigation.vue
│   └── ...
├── composables/               # Logique réutilisable (Composition API)
│   ├── useFlights.ts
│   ├── useAirlines.ts
│   ├── useAirports.ts
│   └── ...
├── api/                       # Client API généré avec Orval
│   ├── client/
│   └── types/
├── assets/                    # Images, styles globaux
│   └── styles/
└── lib/                       # Utilitaires et helpers
```

---

## Architecture

### Composition API + TypeScript

L'application utilise la Composition API de Vue avec TypeScript pour une meilleure réutilisabilité et typage.

**Composables** : Logique métier encapsulée et réutilisable

```typescript
import { useFlights } from '@/composables/useFlights'

const { flights, loading, searchFlights } = useFlights()
```

**Composants** : UI réutilisables avec slots et props typées

```vue
<template>
  <FlightCard :flight="flight" @select="selectFlight" />
</template>
```

---

### Routeur

Le routeur est configuré dans `src/router/index.ts`

Routes principales :

- `/` - Accueil
- `/flights` - Recherche de vols
- `/airlines` - Gestion des compagnies
- `/airports` - Gestion des aéroports

---

## Ressources

- [Vue 3 Documentation](https://vuejs.org)
- [TypeScript in Vue](https://vuejs.org/guide/typescript/overview.html)
- [Vite](https://vitejs.dev)
- [Vue Router](https://router.vuejs.org)
- [Composition API](https://vuejs.org/guide/extras/composition-api-faq.html)
