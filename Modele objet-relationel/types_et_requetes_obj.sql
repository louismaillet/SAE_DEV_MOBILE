-- Définition des Types Complexes
CREATE OR REPLACE TYPE IndicesQualite AS OBJECT (
    nom VARCHAR2(50),
    chiffre1 NUMBER,    
    chiffre2 NUMBER
);
/

CREATE OR REPLACE TYPE EQUIPAGE AS OBJECT (
    nom VARCHAR2(50),
    fonction VARCHAR2(50)
);
/

-- Définition des types de collections
CREATE OR REPLACE TYPE indice_liste AS TABLE OF IndicesQualite;
/
CREATE OR REPLACE TYPE equipage_list AS TABLE OF EQUIPAGE;
/

-- Modification de la table VOL et Ajout des données
ALTER TABLE VOL ADD (
    indices indice_liste,
    equipages equipage_list
)
NESTED TABLE indices STORE AS indices_store
NESTED TABLE equipages STORE AS equipages_store;

-- Requêtes Objet-Relationnel

-- 1. Nombre de personnes par fonction dans l'équipage
SELECT Vol.num_vol, Equi.fonction, COUNT(*) AS nombre_personnes
FROM VOL Vol, TABLE(Vol.equipages) Equi 
GROUP BY Vol.num_vol, Equi.fonction
ORDER BY Vol.num_vol, Equi.fonction;

-- 2. Nombre de vols par pilote
SELECT Equi.nom AS nom_pilote, COUNT(DISTINCT Vol.num_vol) AS nombre_vols
FROM VOL Vol, TABLE(Vol.equipages) Equi 
WHERE Equi.fonction = 'Pilote'
GROUP BY Equi.nom
ORDER BY Equi.nom;

-- 3. Impact de chaque indice de qualité
SELECT Vol.num_vol, Indice.nom AS nom_indice,
       (Indice.chiffre1 * Indice.chiffre2) AS impact_indice
FROM VOL Vol, TABLE(Vol.indices) Indice
ORDER BY Vol.num_vol, Indice.nom;

-- 4. Impact moyen par type d'indice
SELECT Indice.nom AS nom_indice,
       AVG(Indice.chiffre1 * Indice.chiffre2) AS impact_moyen
FROM VOL Vol, TABLE(Vol.indices) Indice
GROUP BY Indice.nom 
ORDER BY Indice.nom;