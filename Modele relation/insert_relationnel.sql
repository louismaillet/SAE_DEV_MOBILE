-- Nettoyage avant insertion
DELETE FROM VOL;

-- Vols directs depuis Paris
INSERT INTO VOL VALUES (101, 'Air France', 'France', 'Paris', 'CDG', 'T2E', TO_TIMESTAMP('2026-04-02 08:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Royaume-Uni', 'Londres', 'LHR', 'T5', TO_TIMESTAMP('2026-04-02 09:15:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO VOL VALUES (102, 'Air France', 'France', 'Paris', 'CDG', 'T2F', TO_TIMESTAMP('2026-04-02 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Espagne', 'Madrid', 'MAD', 'T4', TO_TIMESTAMP('2026-04-02 12:00:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO VOL VALUES (103, 'EasyJet', 'France', 'Paris', 'ORY', 'T1', TO_TIMESTAMP('2026-04-02 14:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Italie', 'Rome', 'FCO', 'T3', TO_TIMESTAMP('2026-04-02 16:00:00', 'YYYY-MM-DD HH24:MI:SS'));

-- Correspondances (Depuis Londres, Madrid, Rome)
INSERT INTO VOL VALUES (201, 'British Airways', 'Royaume-Uni', 'Londres', 'LHR', 'T5', TO_TIMESTAMP('2026-04-02 11:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'USA', 'New York', 'JFK', 'T7', TO_TIMESTAMP('2026-04-02 14:00:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO VOL VALUES (202, 'Iberia', 'Espagne', 'Madrid', 'MAD', 'T4', TO_TIMESTAMP('2026-04-02 15:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Brésil', 'Rio', 'GIG', 'T1', TO_TIMESTAMP('2026-04-03 01:00:00', 'YYYY-MM-DD HH24:MI:SS'));

-- Correspondances (Depuis New York, Rio)
INSERT INTO VOL VALUES (301, 'Delta', 'USA', 'New York', 'JFK', 'T7', TO_TIMESTAMP('2026-04-02 18:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Japon', 'Tokyo', 'HND', 'T3', TO_TIMESTAMP('2026-04-03 21:00:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO VOL VALUES (302, 'LATAM', 'Brésil', 'Rio', 'GIG', 'T1', TO_TIMESTAMP('2026-04-03 04:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Chili', 'Santiago', 'SCL', 'T2', TO_TIMESTAMP('2026-04-03 08:30:00', 'YYYY-MM-DD HH24:MI:SS'));

-- Cas de test pour les boucles (Santiago -> Paris)
INSERT INTO VOL VALUES (401, 'Air France', 'Chili', 'Santiago', 'SCL', 'T2', TO_TIMESTAMP('2026-04-03 12:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'France', 'Paris', 'CDG', 'T2E', TO_TIMESTAMP('2026-04-04 06:00:00', 'YYYY-MM-DD HH24:MI:SS'));

COMMIT;