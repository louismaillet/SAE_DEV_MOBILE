UPDATE VOL SET indices = indice_liste(IndicesQualite('Confort', 9, 2), IndicesQualite('Repas', 8, 1)),
equipages = equipage_list(EQUIPAGE('Belaarous', 'Pilote'), EQUIPAGE('El Azhar', 'Pilote'), EQUIPAGE('Maillet', 'Steward'))
WHERE num_vol = 1;

UPDATE VOL SET indices = indice_liste(IndicesQualite('Ponctualite', 10, 3), IndicesQualite('Service Bord', 7, 2)),
equipages = equipage_list(EQUIPAGE('Dupont', 'Pilote'), EQUIPAGE('Durand', 'Hotesse'))
WHERE num_vol = 2;
COMMIT;