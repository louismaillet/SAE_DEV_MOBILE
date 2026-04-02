// Nettoyage
MATCH (n) DETACH DELETE n;

// Création des villes
CREATE (p:Ville {nom:"Paris"}), (l:Ville {nom:"Londres"}), (m:Ville {nom:"Madrid"}), 
       (ny:Ville {nom:"New York"}), (t:Ville {nom:"Tokyo"}), (r:Ville {nom:"Rio"}),
       (s:Ville {nom:"Santiago"}), (d:Ville {nom:"Dubaï"}), (si:Ville {nom:"Singapour"});

// Création des vols (Arcs)
CREATE (p)-[:VOL]->(l), (p)-[:VOL]->(m), (p)-[:VOL]->(d);
CREATE (l)-[:VOL]->(ny), (m)-[:VOL]->(r), (d)-[:VOL]->(si);
CREATE (ny)-[:VOL]->(t), (r)-[:VOL]->(s), (si)-[:VOL]->(t);
CREATE (s)-[:VOL]->(p); // La boucle de retour

// Test d'un chemin alternatif plus long
CREATE (p)-[:VOL]->(ny);