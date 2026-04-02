-- Requêtes
SELECT V.num_vol, E.fonction, COUNT(*) FROM VOL V, TABLE(V.equipages) E GROUP BY V.num_vol, E.fonction;
SELECT V.num_vol, I.nom, (I.chiffre1 * I.chiffre2) as impact FROM VOL V, TABLE(V.indices) I;