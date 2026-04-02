// Nettoyage de la base existante
MATCH (n) DETACH DELETE n;

// Création des nœuds (Villes)
CREATE (p:Ville {nom:"Paris"}), 
       (l:Ville {nom:"Londres"}), 
       (m:Ville {nom:"Madrid"}), 
       (ny:Ville {nom:"New York"}), 
       (t:Ville {nom:"Tokyo"}), 
       (r:Ville {nom:"Rio"}),
       (s:Ville {nom:"Santiago"}), 
       (d:Ville {nom:"Dubaï"}), 
       (si:Ville {nom:"Singapour"});

// Création des relations (Vols directs)
CREATE (p)-[:VOL]->(l), (p)-[:VOL]->(m), (p)-[:VOL]->(d);
CREATE (l)-[:VOL]->(ny), (m)-[:VOL]->(r), (d)-[:VOL]->(si);
CREATE (ny)-[:VOL]->(t), (r)-[:VOL]->(s), (si)-[:VOL]->(t);
CREATE (s)-[:VOL]->(p);

// Ajout d'un chemin alternatif pour tester le "shortestPath"
CREATE (p)-[:VOL]->(ny);