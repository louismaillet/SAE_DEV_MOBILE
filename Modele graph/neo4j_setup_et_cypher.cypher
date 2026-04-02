// Initialisation du Graphe (Noeuds et Relations)
CREATE (:Ville {nom:"Paris"});
CREATE (:Ville {nom:"Rio"});
CREATE (:Ville {nom:"New York"});
CREATE (:Ville {nom:"Tokyo"});
CREATE (:Ville {nom:"Londres"});

MATCH (a:Ville {nom:"Paris"}), (b:Ville {nom:"Rio"}) CREATE (a)-[:VOL]->(b);
MATCH (a:Ville {nom:"Paris"}), (b:Ville {nom:"New York"}) CREATE (a)-[:VOL]->(b);
MATCH (a:Ville {nom:"New York"}), (b:Ville {nom:"Tokyo"}) CREATE (a)-[:VOL]->(b);
MATCH (a:Ville {nom:"Londres"}), (b:Ville {nom:"Paris"}) CREATE (a)-[:VOL]->(b);

// Requête : Distances entre villes (Directes ou Indirectes)
MATCH (v1:Ville), (v2:Ville)
WHERE v1.nom <> v2.nom
MATCH path = shortestPath((v1)-[:VOL*]->(v2))
RETURN v1.nom AS Depart, 
       v2.nom AS Arrivee, 
       length(path) AS Distance
ORDER BY Depart;