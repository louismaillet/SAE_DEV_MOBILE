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

INSERT INTO PAYS (id_pays, nom_pays) VALUES (1, 'France');
INSERT INTO PAYS (id_pays, nom_pays) VALUES (2, 'USA');
INSERT INTO VILLE (id_ville, nom_ville, id_pays) VALUES (1, 'Paris', 1);
INSERT INTO VILLE (id_ville, nom_ville, id_pays) VALUES (2, 'New York', 2);
INSERT INTO AEROPORT (id_aeroport, nom_aeroport, id_ville) VALUES (1, 'CDG', 1);
INSERT INTO AEROPORT (id_aeroport, nom_aeroport, id_ville) VALUES (2, 'JFK', 2);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (1, 'CDG256', 1);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (5, 'JFK625', 2);
INSERT INTO COMPAGNIE (id_compagnie, nom_compagnie) VALUES (1, 'Air France');
INSERT INTO VOL VALUES (1001, TO_TIMESTAMP('2023-07-01 10:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-07-01 18:00:00','YYYY-MM-DD HH24:MI:SS'), 1, 5, 1, 
indice_liste(
    IndicesQualite('carbonne', 3, 4), 
    IndicesQualite('securite', 4, 5),
    IndicesQualite('prix', 4, 3)
    ),
equipage_list(
    EQUIPAGE('Alice Dupont', 'Pilote'),
    EQUIPAGE('Bob Martin', 'Co-Pilote'),
    EQUIPAGE('Claire Durand', 'Hôtesse'),
    EQUIPAGE('David Bernard', 'Steward'),
    EQUIPAGE('Eva Moreau', 'Steward'),
    EQUIPAGE('Frank Leroy', 'Pilote')
    )
);

INSERT INTO VOL VALUES (1002, TO_TIMESTAMP('2023-07-02 14:30:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-07-02 22:30:00','YYYY-MM-DD HH24:MI:SS'), 5, 1, 1, 
indice_liste(
    IndicesQualite('carbonne', 2, 3), 
    IndicesQualite('securite', 5, 5),
    IndicesQualite('prix', 3, 4)
    ),
equipage_list(
    EQUIPAGE('Georges Petit', 'Pilote'),
    EQUIPAGE('Hélène Girard', 'Co-Pilote'),
    EQUIPAGE('Isabelle Blanc', 'Chef Hôtesse'),
    EQUIPAGE('Jacques Leclerc', 'Hôtesse'),
    EQUIPAGE('Karine Dubois', 'Hôtesse'),
    EQUIPAGE('Laurent Michel', 'Steward'),
    EQUIPAGE('Marie Fournier', 'Steward'),
    EQUIPAGE('Nicolas Gaillard', 'Steward'),
    EQUIPAGE('Olivier Renard', 'Agent Sécurité'),
    EQUIPAGE('Patricia Dufour', 'Hôtesse'),
    EQUIPAGE('Alice Dupont', 'Pilote'))
);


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
    V.num_vol,
    E.fonction,
    COUNT(*) AS nombre_personnes
FROM VOL V,
     TABLE(V.equipages) E 
GROUP BY V.num_vol, E.fonction
ORDER BY V.num_vol, E.fonction;

-- our chaque pilote, indiquer combien des vols lui sont associ´es.
SELECT 
    E.nom nom_pilote,
    COUNT(DISTINCT V.num_vol) nombre_vols
FROM VOL V,
     TABLE(V.equipages) E 
WHERE E.fonction = 'Pilote'
GROUP BY E.nom
ORDER BY E.nom;

--  L’impact d’un indice de qualit´e est donn´e par le produit de sa valeur et du poids
-- que lui est attribu´e. Pour chaque vol, indiquer l’impact de chaque indice de qualit´e.


SELECT 
    V.num_vol,
    I.nom AS nom_indice,
    I.chiffre1 AS valeur_indice,
    I.chiffre2 AS poids_indice,
    (I.chiffre1 * I.chiffre2) AS impact_indice
FROM VOL V,
        TABLE(V.indices) I
ORDER BY V.num_vol, I.nom;

-- Pour chaque indice de qualit´e, calculer son impact moyen.
SELECT 
    I.nom AS nom_indice,
    AVG(I.chiffre1 * I.chiffre2) AS impact_moyen
FROM VOL V,
        TABLE(V.indices) I
GROUP BY I.nom 
ORDER BY I.nom;
