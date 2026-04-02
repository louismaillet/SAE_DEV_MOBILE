-- Création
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

-- Requêtes
-- Vols directs
SELECT DISTINCT ville_arriver FROM VOL WHERE ville_depart = 'Paris';

-- 1 correspondance
SELECT DISTINCT V2.ville_arriver FROM VOL V1 JOIN VOL V2 ON V1.aeroport_arriver = V2.aeroport_depart
WHERE V1.ville_depart = 'Paris' AND V2.date_heure_depart > V1.date_heure_arrivee AND V2.ville_arriver <> 'Paris';

-- n-correspondances (Récursif)
WITH accessibles (v_dep, v_curr, h_arr) AS (
    SELECT ville_depart, ville_arriver, date_heure_arrivee FROM VOL WHERE ville_depart = 'Paris'
    UNION ALL
    SELECT a.v_dep, v.ville_arriver, v.date_heure_arrivee FROM accessibles a
    JOIN VOL v ON v.ville_depart = a.v_curr AND v.date_heure_depart >= a.h_arr
)
CYCLE v_curr SET est_cycle TO 'O' DEFAULT 'N'
SELECT DISTINCT v_curr FROM accessibles WHERE v_curr <> 'Paris' AND est_cycle = 'N';