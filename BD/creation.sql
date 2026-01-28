
-- meilleur affichage des résultats
SET LINESIZE 200;
SET PAGESIZE 50;
COLUMN nom_ville FORMAT A15;
COLUMN nom_aeroport FORMAT A10;
COLUMN nom_terminal FORMAT A10;
COLUMN heure_depart FORMAT A25;
COLUMN heure_arrivee FORMAT A25;
SET NUMWIDTH 10;
-- supprimer les tables
DROP TABLE VOL CASCADE CONSTRAINTS;
DROP TABLE COMPAGNIE CASCADE CONSTRAINTS;
DROP TABLE TERMINAL CASCADE CONSTRAINTS;
DROP TABLE AEROPORT CASCADE CONSTRAINTS;
DROP TABLE VILLE CASCADE CONSTRAINTS;
DROP TABLE PAYS CASCADE CONSTRAINTS;
PURGE RECYCLEBIN;
-- montrer que l'heure pour les colonnes TIMESTAMP
ALTER SESSION SET NLS_TIMESTAMP_FORMAT = 'HH24:MI:SS';

-- On ajuste la largeur pour que tout tienne sur une ligne
SET LINESIZE 150;
COLUMN HEURE_DEPART FORMAT A10;
COLUMN HEURE_ARRIVEE FORMAT A10;

-- création des tables

CREATE TABLE PAYS (
    id_pays NUMBER PRIMARY KEY,
    nom_pays VARCHAR2(50) NOT NULL
);

CREATE TABLE VILLE (
    id_ville NUMBER PRIMARY KEY,
    nom_ville VARCHAR2(50) NOT NULL,
    id_pays NUMBER NOT NULL,
    CONSTRAINT fk_ville_pays FOREIGN KEY (id_pays) REFERENCES PAYS(id_pays)
);

CREATE TABLE AEROPORT (
    id_aeroport NUMBER PRIMARY KEY,
    nom_aeroport VARCHAR2(15) NOT NULL,
    id_ville NUMBER NOT NULL,
    CONSTRAINT fk_aero_ville FOREIGN KEY (id_ville) REFERENCES VILLE(id_ville)
);

CREATE TABLE TERMINAL (
    id_terminal NUMBER PRIMARY KEY,
    nom_terminal VARCHAR2(10) NOT NULL,
    id_aeroport NUMBER NOT NULL,
    CONSTRAINT fk_term_aero FOREIGN KEY (id_aeroport) REFERENCES AEROPORT(id_aeroport),
    CONSTRAINT unq_term_aero UNIQUE (nom_terminal, id_aeroport)
);

CREATE TABLE COMPAGNIE (
    id_compagnie NUMBER PRIMARY KEY,
    nom_compagnie VARCHAR2(100) NOT NULL
);

CREATE TABLE VOL (
    num_vol NUMBER PRIMARY KEY,
    date_depart DATE NOT NULL,
    heure_depart TIMESTAMP NOT NULL,
    date_arrivee DATE NOT NULL,
    heure_arrivee TIMESTAMP NOT NULL,
    id_terminal_depart NUMBER NOT NULL,
    id_terminal_arrivee NUMBER NOT NULL,
    id_compagnie NUMBER NOT NULL,
    CONSTRAINT fk_vol_term_dep FOREIGN KEY (id_terminal_depart) REFERENCES TERMINAL(id_terminal),
    CONSTRAINT fk_vol_term_arr FOREIGN KEY (id_terminal_arrivee) REFERENCES TERMINAL(id_terminal),
    CONSTRAINT fk_vol_cie FOREIGN KEY (id_compagnie) REFERENCES COMPAGNIE(id_compagnie)
);

