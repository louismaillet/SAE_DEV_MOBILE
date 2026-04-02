# SAE 4.01a — Développement d'une application complexe (Groupe 22)

Ce dépôt contient l'ensemble des travaux réalisés pour la SAE 4.01a, portant sur la modélisation et l'exploitation d'une base de données de vols selon différents paradigmes (Relationnel, Objet-Relationnel, Déductif et Graphe).

## 👥 Membres du groupe
- **Yassine El Azhar** 👑
- **Louis Maillet**
- **Yassine Belaarous**

---

## 📁 Structure du dépôt

Le projet est organisé par modèle de données. Chaque dossier contient les scripts de création et les requêtes associées :

* **`/Modele-Relationnel`** : Schéma SQL standard (Oracle), requêtes de recherche de villes et gestion des correspondances (CTE récursives).
* **`/Modele-Objet-Relationnel`** : Implémentation des types complexes (`IndicesQualite`, `EQUIPAGE`) et manipulation des tables imbriquées (*Nested Tables*).
* **`/Modele-Datalog`** : Logique déductive pour le calcul de trajets complexes et de parité de connexions.
* **`/Modele-Graphe`** : Modélisation Noeuds/Relations sous Neo4J et requêtes de plus court chemin en Cypher.

---

## 🚀 Installation et Lancement

### 1. Cloner le dépôt
```bash
git clone https://github.com/louismaillet/SAE_DEV_MOBILE.git
cd SAE_DEV_MOBILE
```

### 2. Environnement Oracle (Relationnel & Objet-Relationnel)
Connectez-vous à votre instance Oracle :
```bash
rlwrap sqlplus login/mdp@ora12
```
Exécutez les scripts dans l'ordre suivant :
```sql
-- Pour le modèle classique
@Modele-Relationnel/schema_et_requetes.sql

-- Pour le modèle objet
@Modele-Objet-Relationnel/types_et_requetes_obj.sql
```

### 3. Environnement Neo4J (Graphe)
Copiez le contenu du fichier `Modele-Graphe/neo4j_setup_et_cypher.cypher` dans la console Neo4J (Browser ou Cypher-shell) pour générer les nœuds `:Ville` et les relations `:VOL`.

---

## 🛠️ Aperçu des fonctionnalités
| Modèle | Point clé |
| :--- | :--- |
| **Relationnel** | Algorithme de recherche de chemins avec récursivité SQL. |
| **Objet** | Stockage d'objets métiers directement dans les colonnes. |
| **Datalog** | Déduction logique des trajets impairs et gestion des horaires. |
| **Graphe** | Calcul de distance (nombre de sauts) via `shortestPath`. |

---
*Département Informatique, Institut Universitaire de Technologie d'Orléans (2026)*