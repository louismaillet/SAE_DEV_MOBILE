// Lister toutes les villes liées (directement ou indirectement)
// avec la distance (nombre d'arcs) par ordre alphabétique
MATCH (v1:Ville), (v2:Ville)
WHERE v1.nom <> v2.nom
MATCH path = shortestPath((v1)-[:VOL*]->(v2))
RETURN v1.nom AS Depart, v2.nom AS Arrivee, length(path) AS Distance
ORDER BY Depart;