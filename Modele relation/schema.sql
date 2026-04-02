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

