SET LINESIZE 300
SET PAGESIZE 100
ALTER SESSION SET NLS_TIMESTAMP_FORMAT = 'DD/MM/YYYY HH24:MI:SS';

-- colonnes formatées pour que tout tienne sur une ligne
COLUMN num_vol            FORMAT 9999
COLUMN date_heure_depart  FORMAT A20
COLUMN date_heure_arrivee FORMAT A20
COLUMN terminal_depart    FORMAT A15
COLUMN terminal_arrivee   FORMAT A15
COLUMN aeroport_depart    FORMAT A10
COLUMN aeroport_arrivee   FORMAT A10
COLUMN ville_depart       FORMAT A20
COLUMN ville_arrivee      FORMAT A20
COLUMN nom_terminal_depart FORMAT A15
COLUMN nom_terminal_arrivee FORMAT A15
COLUMN nom_compagnie      FORMAT A25
COLUMN nom_ville          FORMAT A20
COLUMN indices            FORMAT A50
COLUMN equipages          FORMAT A50

-- supprimer les tables
DROP TABLE VOL CASCADE CONSTRAINTS;
DROP TABLE COMPAGNIE CASCADE CONSTRAINTS;
DROP TABLE TERMINAL CASCADE CONSTRAINTS;
DROP TABLE AEROPORT CASCADE CONSTRAINTS;
DROP TABLE VILLE CASCADE CONSTRAINTS;
DROP TABLE PAYS CASCADE CONSTRAINTS;
DROP TYPE equipage_list FORCE;
DROP TYPE indice_liste FORCE;
DROP TYPE EQUIPAGE FORCE;
DROP TYPE IndicesQualite FORCE;
PURGE RECYCLEBIN;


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

CREATE TYPE IndicesQualite AS OBJECT (
    nom VARCHAR2(50),
    chiffre1 NUMBER,    
    chiffre2 NUMBER
);
/

CREATE TYPE EQUIPAGE AS OBJECT (
    nom VARCHAR2(50),
    fonction VARCHAR2(50)
);
/
CREATE TYPE indice_liste AS TABLE OF IndicesQualite;  
/
CREATE TYPE equipage_list AS TABLE OF EQUIPAGE;
/   
CREATE TABLE VOL (
    num_vol NUMBER PRIMARY KEY,
    date_heure_depart TIMESTAMP NOT NULL,
    date_heure_arrivee TIMESTAMP NOT NULL,
    id_terminal_depart NUMBER NOT NULL,
    id_terminal_arrivee NUMBER NOT NULL,
    id_compagnie NUMBER NOT NULL,
    indices indice_liste,
    equipages equipage_list,
    CONSTRAINT fk_vol_term_dep FOREIGN KEY (id_terminal_depart) REFERENCES TERMINAL(id_terminal),
    CONSTRAINT fk_vol_term_arr FOREIGN KEY (id_terminal_arrivee) REFERENCES TERMINAL(id_terminal),
    CONSTRAINT fk_vol_cie FOREIGN KEY (id_compagnie) REFERENCES COMPAGNIE(id_compagnie)
)
NESTED TABLE indices STORE AS indices_store
NESTED TABLE equipages STORE AS equipages_store;

