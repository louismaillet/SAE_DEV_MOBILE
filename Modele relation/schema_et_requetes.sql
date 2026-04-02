-- Création de la table VOL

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

-- Requêtes de recherche (Villes au départ de Paris)

-- 1. Vols directs
SELECT DISTINCT ville_arriver 
FROM VOL
WHERE ville_depart = 'Paris';

-- 2. Vols avec UNE correspondance
SELECT DISTINCT V2.ville_arriver
FROM VOL V1
JOIN VOL V2 ON V1.ville_arriver = V2.ville_depart 
           AND V1.pays_arriver = V2.pays_depart
WHERE V1.ville_depart = 'Paris'
  AND V2.date_heure_depart > V1.date_heure_arrivee
  AND V2.ville_arriver <> 'Paris';

-- 3. Vols avec DEUX correspondances
SELECT DISTINCT V3.ville_arriver
FROM VOL V1
JOIN VOL V2 ON V1.ville_arriver = V2.ville_depart 
           AND V1.pays_arriver = V2.pays_depart
JOIN VOL V3 ON V2.ville_arriver = V3.ville_depart 
           AND V2.pays_arriver = V3.pays_depart
WHERE V1.ville_depart = 'Paris'
  AND V2.date_heure_depart > V1.date_heure_arrivee
  AND V3.date_heure_depart > V2.date_heure_arrivee
  AND V3.ville_arriver <> 'Paris';

-- 4. Nombre quelconque de correspondances
WITH villes_accessibles (ville_origine, ville_courante, date_heure_arrivee) AS (
    SELECT ville_depart, ville_arriver, date_heure_arrivee
    FROM VOL
    WHERE ville_depart = 'Paris'
    UNION ALL
    SELECT va.ville_origine, v.ville_arriver, v.date_heure_arrivee
    FROM villes_accessibles va
    JOIN VOL v ON v.ville_depart = va.ville_courante
              AND v.date_heure_depart >= va.date_heure_arrivee
)
CYCLE ville_courante SET est_cycle TO 'O' DEFAULT 'N'
SELECT DISTINCT ville_courante AS ville_accessible
FROM villes_accessibles
WHERE ville_courante <> 'Paris'
  AND est_cycle = 'N'
ORDER BY ville_accessible;