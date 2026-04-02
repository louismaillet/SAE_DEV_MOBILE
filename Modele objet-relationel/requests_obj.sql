-- Requêtes

-- Requête 1 : Nombre de membres d'équipage par fonction pour chaque vol
SELECT V.num_vol, E.fonction, COUNT(*) FROM VOL V, TABLE(V.equipages) E GROUP BY V.num_vol, E.fonction;

-- Requête 2 : Calcul de l'impact de chaque indice de qualité (valeur * poids) par vol
SELECT V.num_vol, I.nom, (I.chiffre1 * I.chiffre2) as impact FROM VOL V, TABLE(V.indices) I;

-- Requête 3 : Détails complets des impacts par vol
SELECT Vol.num_vol, Indice.nom AS nom_indice, Indice.chiffre1 AS valeur, Indice.chiffre2 AS poids, (Indice.chiffre1 * Indice.chiffre2) AS impact FROM VOL Vol, TABLE(Vol.indices) Indice ORDER BY Vol.num_vol, Indice.nom;

-- Requête 4 : Impact moyen par type d'indice
SELECT Indice.nom AS nom_indice, AVG(Indice.chiffre1 * Indice.chiffre2) AS impact_moyen FROM VOL Vol, TABLE(Vol.indices) Indice GROUP BY Indice.nom ORDER BY Indice.nom;