-- Insertion
INSERT INTO VOL (num_vol, compagnie, ville_depart, ville_arriver, date_heure_depart, date_heure_arrivee, indices, equipages)
VALUES (777, 'Air France', 'Paris', 'Tokyo', TO_TIMESTAMP('2026-04-02 23:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-04-03 18:00:00', 'YYYY-MM-DD HH24:MI:SS'),
    indice_liste(
        IndicesQualite('Ponctualité', 9, 3),
        IndicesQualite('Service Bord', 8, 2),
        IndicesQualite('Propreté', 10, 1)
    ),
    equipage_list(
        EQUIPAGE('Belaarous', 'Pilote'),
        EQUIPAGE('El Azhar', 'Pilote'),
        EQUIPAGE('Maillet', 'Chef de Cabine'),
        EQUIPAGE('Dupont', 'Steward'),
        EQUIPAGE('Durand', 'Hôtesse')
    )
);

INSERT INTO VOL (num_vol, compagnie, ville_depart, ville_arriver, date_heure_depart, date_heure_arrivee, indices, equipages)
VALUES (888, 'Lufthansa', 'Francfort', 'New York', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + 1,
    indice_liste(
        IndicesQualite('Ponctualité', 4, 3),
        IndicesQualite('Repas', 5, 2)
    ),
    equipage_list(
        EQUIPAGE('Muller', 'Pilote'),
        EQUIPAGE('Schmidt', 'Co-Pilote')
    )
);

COMMIT;