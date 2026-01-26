DROP TABLE IF EXISTS VOL;
DROP TABLE IF EXISTS COMPAGNIE;
DROP TABLE IF EXISTS TERMINAL;
DROP TABLE IF EXISTS AEROPORT;
DROP TABLE IF EXISTS VILLE;
DROP TABLE IF EXISTS PAYS;


-- Création des pays
CREATE TABLE PAYS (
    id_pays INT PRIMARY KEY,
    nom_pays VARCHAR(100) NOT NULL
);

CREATE TABLE VILLE (
    id_ville INT PRIMARY KEY,
    nom_ville VARCHAR(100) NOT NULL,
    id_pays INT NOT NULL,
    FOREIGN KEY (id_pays) REFERENCES PAYS(id_pays)
);

CREATE TABLE AEROPORT (
    id_aeroport INT PRIMARY KEY,
    nom_aeroport VARCHAR(100) NOT NULL,
    id_ville INT NOT NULL,
    FOREIGN KEY (id_ville) REFERENCES VILLE(id_ville)
);

CREATE TABLE TERMINAL (
    id_terminal INT PRIMARY KEY,
    nom_terminal VARCHAR(50) NOT NULL,
    id_aeroport INT NOT NULL,
    FOREIGN KEY (id_aeroport) REFERENCES AEROPORT(id_aeroport),
    CONSTRAINT unique_terminal_per_aeroport UNIQUE (nom_terminal, id_aeroport)
);

CREATE TABLE COMPAGNIE (
    id_compagnie INT PRIMARY KEY,
    nom_compagnie VARCHAR(100) NOT NULL
);

CREATE TABLE VOL (
    num_vol INT PRIMARY KEY,
    date_depart DATE NOT NULL,
    heure_depart TIME NOT NULL,
    date_arrivee DATE NOT NULL,
    heure_arrivee TIME NOT NULL,
    id_terminal_depart INT NOT NULL,
    id_terminal_arrivee INT NOT NULL,
    id_compagnie INT NOT NULL,
    FOREIGN KEY (id_terminal_depart) REFERENCES TERMINAL(id_terminal),
    FOREIGN KEY (id_terminal_arrivee) REFERENCES TERMINAL(id_terminal),
    FOREIGN KEY (id_compagnie) REFERENCES COMPAGNIE(id_compagnie)
);

