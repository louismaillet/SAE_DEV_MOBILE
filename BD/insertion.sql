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

-- 1. PAYS (IDs 1-2 already inserted in creation.sql)
INSERT INTO PAYS (id_pays, nom_pays) VALUES (3, 'Brésil');
INSERT INTO PAYS (id_pays, nom_pays) VALUES (4, 'Allemagne');
INSERT INTO PAYS (id_pays, nom_pays) VALUES (5, 'Japon');

-- 2. VILLE (IDs 1-2 already inserted in creation.sql)
INSERT INTO VILLE (id_ville, nom_ville, id_pays) VALUES (3, 'Los Angeles', 2);
INSERT INTO VILLE (id_ville, nom_ville, id_pays) VALUES (4, 'Rio de Janeiro', 3);
INSERT INTO VILLE (id_ville, nom_ville, id_pays) VALUES (5, 'Berlin', 4);
INSERT INTO VILLE (id_ville, nom_ville, id_pays) VALUES (6, 'Tokyo', 5);

-- 3. AEROPORT (IDs 1-2 already inserted in creation.sql)
INSERT INTO AEROPORT (id_aeroport, nom_aeroport, id_ville) VALUES (3, 'LAX', 3);
INSERT INTO AEROPORT (id_aeroport, nom_aeroport, id_ville) VALUES (4, 'GIG', 4);
INSERT INTO AEROPORT (id_aeroport, nom_aeroport, id_ville) VALUES (5, 'TXL', 5);
INSERT INTO AEROPORT (id_aeroport, nom_aeroport, id_ville) VALUES (6, 'HND', 6);

-- 4. TERMINAL (IDs 1 and 5 already inserted in creation.sql)
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (2, 'CDG789', 1);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (3, 'LAX345', 3);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (4, 'LAX890', 3);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (6, 'JFK754', 2);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (7, 'GIG12', 4);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (8, 'GIG761', 4);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (9, 'TXL1', 5);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (10, 'TXL2', 5);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (11, 'HND1', 6);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (12, 'HND2', 6);

-- 5. COMPAGNIE (ID 1 already inserted in creation.sql)
INSERT INTO COMPAGNIE (id_compagnie, nom_compagnie) VALUES (2, 'Delta Airlines');
INSERT INTO COMPAGNIE (id_compagnie, nom_compagnie) VALUES (3, 'Lufthansa');
INSERT INTO COMPAGNIE (id_compagnie, nom_compagnie) VALUES (4, 'Japan Airlines');

-- 6. VOLS (Dates et Heures synchronisées)
-- Paris -> New York
INSERT INTO VOL VALUES (405, TO_TIMESTAMP('2023-07-02 07:15:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-07-02 15:15:00','YYYY-MM-DD HH24:MI:SS'), 1, 5, 1, indice_liste(), equipage_list());
INSERT INTO VOL VALUES (404, TO_TIMESTAMP('2023-07-02 06:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-07-02 14:00:00','YYYY-MM-DD HH24:MI:SS'), 1, 6, 4, indice_liste(), equipage_list());

-- Paris -> LA / Rio
INSERT INTO VOL VALUES (406, TO_TIMESTAMP('2023-07-03 11:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-07-03 19:00:00','YYYY-MM-DD HH24:MI:SS'), 2, 3, 2, indice_liste(), equipage_list());
INSERT INTO VOL VALUES (408, TO_TIMESTAMP('2023-07-03 11:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-07-03 19:00:00','YYYY-MM-DD HH24:MI:SS'), 2, 7, 2, indice_liste(), equipage_list());

-- LA -> Rio / Berlin
INSERT INTO VOL VALUES (407, TO_TIMESTAMP('2023-07-03 20:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-07-04 04:00:00','YYYY-MM-DD HH24:MI:SS'), 3, 7, 2, indice_liste(), equipage_list());
INSERT INTO VOL VALUES (411, TO_TIMESTAMP('2023-07-03 08:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-07-03 16:00:00','YYYY-MM-DD HH24:MI:SS'), 4, 9, 2, indice_liste(), equipage_list());

-- NY -> LA
INSERT INTO VOL VALUES (410, TO_TIMESTAMP('2023-07-02 16:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-07-02 22:00:00','YYYY-MM-DD HH24:MI:SS'), 5, 4, 1, indice_liste(), equipage_list());

-- Berlin -> Rio / NY
INSERT INTO VOL VALUES (777, TO_TIMESTAMP('2023-09-15 14:30:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-09-15 22:30:00','YYYY-MM-DD HH24:MI:SS'), 10, 7, 3, indice_liste(), equipage_list());
INSERT INTO VOL VALUES (412, TO_TIMESTAMP('2023-07-04 10:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-07-05 04:00:00','YYYY-MM-DD HH24:MI:SS'), 9, 5, 3, indice_liste(), equipage_list());

-- Rio -> Tokyo
INSERT INTO VOL VALUES (413, TO_TIMESTAMP('2023-07-05 09:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-07-05 17:00:00','YYYY-MM-DD HH24:MI:SS'), 7, 11, 1, indice_liste(), equipage_list());


-- 1. Nouvelles Villes
INSERT INTO VILLE (id_ville, nom_ville, id_pays) VALUES (7, 'V1', 1);
INSERT INTO VILLE (id_ville, nom_ville, id_pays) VALUES (8, 'V2', 5);
INSERT INTO VILLE (id_ville, nom_ville, id_pays) VALUES (9, 'V3', 5);
INSERT INTO VILLE (id_ville, nom_ville, id_pays) VALUES (10, 'V4', 5);

-- 2. Nouveaux Aéroports
INSERT INTO AEROPORT (id_aeroport, nom_aeroport, id_ville) VALUES (7, 'ARE1', 7);
INSERT INTO AEROPORT (id_aeroport, nom_aeroport, id_ville) VALUES (8, 'ARE2', 8);
INSERT INTO AEROPORT (id_aeroport, nom_aeroport, id_ville) VALUES (9, 'ARE3', 9);
INSERT INTO AEROPORT (id_aeroport, nom_aeroport, id_ville) VALUES (10, 'ARE4', 10);

-- 3. Nouveaux Terminaux
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (13, 'T5', 7);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (14, 'T3', 8);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (15, 'T1', 9);
INSERT INTO TERMINAL (id_terminal, nom_terminal, id_aeroport) VALUES (16, 'T1', 10);

-- 4. Vols qui fait paris -> V1 -> V2 -> V3 -> V4
INSERT INTO VOL VALUES (501, TO_TIMESTAMP('2023-10-01 08:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-10-01 09:30:00','YYYY-MM-DD HH24:MI:SS'), 1, 13, 1, indice_liste(), equipage_list());
INSERT INTO VOL VALUES (502, TO_TIMESTAMP('2023-10-01 12:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-10-01 22:00:00','YYYY-MM-DD HH24:MI:SS'), 13, 14, 3, indice_liste(), equipage_list());
INSERT INTO VOL VALUES (503, TO_TIMESTAMP('2023-10-02 01:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-10-02 13:00:00','YYYY-MM-DD HH24:MI:SS'), 14, 15, 4, indice_liste(), equipage_list());
INSERT INTO VOL VALUES (504, TO_TIMESTAMP('2023-10-02 16:00:00','YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2023-10-03 02:00:00','YYYY-MM-DD HH24:MI:SS'), 15, 16, 2, indice_liste(), equipage_list());

COMMIT;