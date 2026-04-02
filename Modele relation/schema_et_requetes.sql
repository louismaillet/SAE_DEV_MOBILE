-- Création de la table
CREATE TABLE VOL (
    num_vol NUMBER NOT NULL,
    compagnie VARCHAR2(50) NOT NULL,
    pays_depart VARCHAR2(50) NOT NULL,
    ville_depart VARCHAR2(50) NOT NULL,
    aeroport_depart VARCHAR2(100) NOT NULL,
    terminal_depart VARCHAR2(10) NOT NULL,
    date_heure_depart TIMESTAMP NOT NULL,
    pays_arriver VARCHAR2(50) NOT NULL,
    ville_arriver VARCHAR2(50) NOT NULL,
    aeroport_arriver VARCHAR2(100) NOT NULL,
    terminal_arrivee VARCHAR2(10) NOT NULL,
    date_heure_arrivee TIMESTAMP NOT NULL,
    PRIMARY KEY (compagnie, num_vol, date_heure_depart)
);

-- Requête 1 : Vols directs au départ de Paris
SELECT DISTINCT ville_arriver 
FROM VOL 
WHERE ville_depart = 'Paris';

-- Requête 2 : Vols avec UNE correspondance (via Aéroport)
SELECT DISTINCT V2.ville_arriver 
FROM VOL V1 
JOIN VOL V2 ON V1.aeroport_arriver = V2.aeroport_depart
WHERE V1.ville_depart = 'Paris' 
  AND V2.date_heure_depart > V1.date_heure_arrivee 
  AND V2.ville_arriver <> 'Paris';

-- Requête 3 : Vols avec DEUX correspondances (via Aéroport)
SELECT DISTINCT V3.ville_arriver 
FROM VOL V1 
JOIN VOL V2 ON V1.aeroport_arriver = V2.aeroport_depart
JOIN VOL V3 ON V2.aeroport_arriver = V3.aeroport_depart
WHERE V1.ville_depart = 'Paris' 
  AND V2.date_heure_depart > V1.date_heure_arrivee 
  AND V3.date_heure_depart > V2.date_heure_arrivee 
  AND V3.ville_arriver <> 'Paris';

-- Requête 4 : Nombre quelconque de correspondances (Récursive optimisée)
WITH trajets (
    aeroport_courant,
    ville_courante,
    date_disponible
) AS (
    SELECT
        v.aeroport_arriver,
        v.ville_arriver,
        v.date_heure_arrivee
    FROM vol v
    WHERE v.ville_depart = 'Paris'

    UNION ALL

    SELECT
        v.aeroport_arriver,
        v.ville_arriver,
        v.date_heure_arrivee
    FROM trajets t
    JOIN vol v
      ON v.aeroport_depart = t.aeroport_courant
     AND v.date_heure_depart > t.date_disponible
)
CYCLE aeroport_courant SET est_boucle TO 'O' DEFAULT 'N'
SELECT DISTINCT ville_courante
FROM trajets
WHERE est_boucle = 'N'
  AND ville_courante <> 'Paris'
ORDER BY ville_courante;