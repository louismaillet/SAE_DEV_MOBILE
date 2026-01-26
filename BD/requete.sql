-- (a) Donner les villes que nous pouvons atteindre par vols directs qui partent de Paris.
SELECT DISTINCT V_Arrivee.nom_ville 
FROM VILLE V_Depart
JOIN AEROPORT A_Depart ON V_Depart.id_ville = A_Depart.id_ville
JOIN TERMINAL T_Depart ON A_Depart.id_aeroport = T_Depart.id_aeroport
JOIN VOL ON T_Depart.id_terminal = VOL.id_terminal_depart
JOIN TERMINAL T_Arrivee ON VOL.id_terminal_arrivee = T_Arrivee.id_terminal
JOIN AEROPORT A_Arrivee ON T_Arrivee.id_aeroport = A_Arrivee.id_aeroport
JOIN VILLE V_Arrivee ON A_Arrivee.id_ville = V_Arrivee.id_ville
WHERE V_Depart.nom_ville = 'Paris';

-- En considérant les horaires des vols, veuillez fournir la liste des villes accessibles
-- depuis Paris avec un vol comprenant UNE correspondance. L’objectif est de permettre aux passagers de réaliser leur correspondance.

-- en gros on recupere la ville paris ensuite on va chercher les vols via les aeroports et terminaux. 
-- puis on fait une jointure sur les vols on recup le terminal d'arrivee du premier vol et le terminal de depart du deuxieme vol
-- ensuite on recupere la destination finale via les aeroports et terminaux again 
-- et on verifie les dates et sinon les horaires et on enleve paris pour evite de faire paris - correspondance - paris qui est inutile




SELECT DISTINCT V_Destination.nom_ville
FROM VILLE V_Paris
JOIN AEROPORT A_Depart ON V_Paris.id_ville = A_Depart.id_ville
JOIN TERMINAL T_Depart ON A_Depart.id_aeroport = T_Depart.id_aeroport
JOIN VOL V1 ON T_Depart.id_terminal = V1.id_terminal_depart
-- correspondance : du vol 1 vers le vol 2
JOIN VOL V2 ON V1.id_terminal_arrivee = V2.id_terminal_depart
-- arriee finale : du vol 2 
JOIN TERMINAL T_Arrivee_Final ON V2.id_terminal_arrivee = T_Arrivee_Final.id_terminal
JOIN AEROPORT A_Arrivee_Final ON T_Arrivee_Final.id_aeroport = A_Arrivee_Final.id_aeroport
JOIN VILLE V_Destination ON A_Arrivee_Final.id_ville = V_Destination.id_ville
WHERE V_Paris.nom_ville = 'Paris'
AND ( V2.date_depart > V1.date_arrivee OR (V2.date_depart = V1.date_arrivee AND V2.heure_depart > V1.heure_arrivee))
AND V_Destination.nom_ville <> 'Paris';


-- En considérant les horaires des vols, veuillez fournir la liste des villes accessibles
-- depuis Paris avec un vol comprenant DEUX correspondances.
SELECT DISTINCT V_Dest.nom_ville
FROM VILLE V_Paris
JOIN AEROPORT A1 ON V_Paris.id_ville = A1.id_ville
JOIN TERMINAL T1 ON A1.id_aeroport = T1.id_aeroport
JOIN VOL Vol1 ON T1.id_terminal = Vol1.id_terminal_depart
-- 1ère correspondance / arrive vol 1
JOIN VOL Vol2 ON Vol1.id_terminal_arrivee = Vol2.id_terminal_depart
-- 2ème correspondance / arrive vol 2
JOIN VOL Vol3 ON Vol2.id_terminal_arrivee = Vol3.id_terminal_depart
-- Destination du vol 3
JOIN TERMINAL T_Final ON Vol3.id_terminal_arrivee = T_Final.id_terminal
JOIN AEROPORT A_Final ON T_Final.id_aeroport = A_Final.id_aeroport
JOIN VILLE V_Dest ON A_Final.id_ville = V_Dest.id_ville
WHERE V_Paris.nom_ville = 'Paris'
AND (Vol2.date_depart > Vol1.date_arrivee OR (Vol2.date_depart = Vol1.date_arrivee AND Vol2.heure_depart > Vol1.heure_arrivee)) -- on verifie juste que la 2eme correspondance part apres l'arrivee de la 1ere
AND (Vol3.date_depart > Vol2.date_arrivee OR (Vol3.date_depart = Vol2.date_arrivee AND Vol3.heure_depart > Vol2.heure_arrivee)) -- idem pour la 3eme
AND V_Dest.nom_ville <> 'Paris'; -- et on enleve paris des resultats