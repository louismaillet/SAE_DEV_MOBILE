
-- Affichage du vol avec les indices de qualité
SELECT 
    num_vol,
    date_heure_depart,
    date_heure_arrivee,
    t1.nom_terminal AS terminal_depart,
    t2.nom_terminal AS terminal_arrivee,
    nom_compagnie,
    indices,
    equipages
FROM VOL
JOIN TERMINAL t1 ON VOL.id_terminal_depart = t1.id_terminal
JOIN TERMINAL t2 ON VOL.id_terminal_arrivee = t2.id_terminal
JOIN COMPAGNIE c ON VOL.id_compagnie = c.id_compagnie;


-- a) Pour chaque vol, donner le nombre de personnes de l’´equipage, par fonction
SELECT 
    Vol.num_vol,
    Equi.fonction,
    COUNT(*) AS nombre_personnes
FROM VOL Vol,
     TABLE(Vol.equipages) Equi 
GROUP BY Vol.num_vol, Equi.fonction
ORDER BY Vol.num_vol, Equi.fonction;

-- our chaque pilote, indiquer combien des vols lui sont associ´es.
SELECT 
    Equi.nom nom_pilote,
    COUNT(DISTINCT Vol.num_vol) nombre_vols
FROM VOL Vol,
     TABLE(Vol.equipages) Equi 
WHERE Equi.fonction = 'Pilote'
GROUP BY Equi.nom
ORDER BY Equi.nom;

--  L’impact d’un indice de qualit´e est donn´e par le produit de sa valeur et du poids
-- que lui est attribu´e. Pour chaque vol, indiquer l’impact de chaque indice de qualit´e.
SELECT 
    Vol.num_vol,
    Indice.nom AS nom_indice,
    Indice.chiffre1 AS valeur_indice,
    Indice.chiffre2 AS poids_indice,
    (Indice.chiffre1 * Indice.chiffre2) AS impact_indice
FROM VOL Vol,
        TABLE(Vol.indices) Indice
ORDER BY Vol.num_vol, Indice.nom;

-- Pour chaque indice de qualité, calculer son impact moyen.
SELECT 
    Indice.nom AS nom_indice,
    AVG(Indice.chiffre1 * Indice.chiffre2) AS impact_moyen
FROM VOL Vol,
        TABLE(Vol.indices) Indice
GROUP BY Indice.nom 
ORDER BY Indice.nom;

-- villes accessibles depuis Paris en 1 vol
SELECT DISTINCT V_Arrivee.nom_ville 
FROM VILLE V_Depart
JOIN AEROPORT A_Depart ON V_Depart.id_ville = A_Depart.id_ville
JOIN TERMINAL T_Depart ON A_Depart.id_aeroport = T_Depart.id_aeroport
JOIN VOL ON T_Depart.id_terminal = VOL.id_terminal_depart
JOIN TERMINAL T_Arrivee ON VOL.id_terminal_arrivee = T_Arrivee.id_terminal
JOIN AEROPORT A_Arrivee ON T_Arrivee.id_aeroport = A_Arrivee.id_aeroport
JOIN VILLE V_Arrivee ON A_Arrivee.id_ville = V_Arrivee.id_ville
WHERE V_Depart.nom_ville = 'Paris';


-- villes accessibles depuis Paris en 2 vols maximum
SELECT DISTINCT V_Destination.nom_ville
FROM VILLE V_Paris
JOIN AEROPORT A_Depart ON V_Paris.id_ville = A_Depart.id_ville
JOIN TERMINAL T_Depart ON A_Depart.id_aeroport = T_Depart.id_aeroport
JOIN VOL V1 ON T_Depart.id_terminal = V1.id_terminal_depart
JOIN VOL V2 ON V1.id_terminal_arrivee = V2.id_terminal_depart
JOIN TERMINAL T_Arrivee_Final ON V2.id_terminal_arrivee = T_Arrivee_Final.id_terminal
JOIN AEROPORT A_Arrivee_Final ON T_Arrivee_Final.id_aeroport = A_Arrivee_Final.id_aeroport
JOIN VILLE V_Destination ON A_Arrivee_Final.id_ville = V_Destination.id_ville
WHERE V_Paris.nom_ville = 'Paris'
AND V2.date_heure_depart > V1.date_heure_arrivee
AND V_Destination.nom_ville <> 'Paris';


-- villes accessible depuis Paris en 3 vols maximum
SELECT DISTINCT V_Dest.nom_ville
FROM VILLE V_Paris
JOIN AEROPORT A1 ON V_Paris.id_ville = A1.id_ville
JOIN TERMINAL T1 ON A1.id_aeroport = T1.id_aeroport
JOIN VOL Vol1 ON T1.id_terminal = Vol1.id_terminal_depart
JOIN VOL Vol2 ON Vol1.id_terminal_arrivee = Vol2.id_terminal_depart
JOIN VOL Vol3 ON Vol2.id_terminal_arrivee = Vol3.id_terminal_depart
JOIN TERMINAL T_Final ON Vol3.id_terminal_arrivee = T_Final.id_terminal
JOIN AEROPORT A_Final ON T_Final.id_aeroport = A_Final.id_aeroport
JOIN VILLE V_Dest ON A_Final.id_ville = V_Dest.id_ville
WHERE V_Paris.nom_ville = 'Paris'
AND Vol2.date_heure_depart > Vol1.date_heure_arrivee
AND Vol3.date_heure_depart > Vol2.date_heure_arrivee
AND V_Dest.nom_ville <> 'Paris';

-- recusivité 
WITH Trajets(ville_actuelle, date_heure_arr, chemin) AS (
   SELECT V.nom_ville, TO_TIMESTAMP('1900-01-01 00:00:00', 'YYYY-MM-DD HH24:MI:SS'), V.nom_ville
   FROM VILLE V WHERE V.nom_ville = 'Paris'
   UNION ALL
   SELECT V_Arr.nom_ville, Vol.date_heure_arrivee,
   T.chemin || V_Arr.nom_ville
   FROM Trajets T
   JOIN VILLE V_Dep      ON T.ville_actuelle = V_Dep.nom_ville
   JOIN AEROPORT A_Dep   ON V_Dep.id_ville = A_Dep.id_ville
   JOIN TERMINAL T_Dep   ON A_Dep.id_aeroport = T_Dep.id_aeroport
   JOIN VOL Vol          ON T_Dep.id_terminal = Vol.id_terminal_depart
   JOIN TERMINAL T_Arr   ON Vol.id_terminal_arrivee = T_Arr.id_terminal
   JOIN AEROPORT A_Arr   ON T_Arr.id_aeroport = A_Arr.id_aeroport
   JOIN VILLE V_Arr      ON A_Arr.id_ville = V_Arr.id_ville
   WHERE Vol.date_heure_depart > T.date_heure_arr
   AND INSTR(T.chemin, V_Arr.nom_ville) = 0 -- verifier que la ville n'est pas déjà dans le chemin pour éviter les cycles
)
SELECT DISTINCT ville_actuelle FROM Trajets WHERE ville_actuelle <> 'Paris';
