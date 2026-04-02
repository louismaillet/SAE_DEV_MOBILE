-- Création des types
CREATE OR REPLACE TYPE IndicesQualite AS OBJECT (nom VARCHAR2(50), chiffre1 NUMBER, chiffre2 NUMBER);
/
CREATE OR REPLACE TYPE EQUIPAGE AS OBJECT (nom VARCHAR2(50), fonction VARCHAR2(50));
/
CREATE OR REPLACE TYPE indice_liste AS TABLE OF IndicesQualite;
/
CREATE OR REPLACE TYPE equipage_list AS TABLE OF EQUIPAGE;
/

-- Modification table
ALTER TABLE VOL ADD (indices indice_liste, equipages equipage_list)
NESTED TABLE indices STORE AS indices_store
NESTED TABLE equipages STORE AS equipages_store;

-- Requêtes
SELECT V.num_vol, E.fonction, COUNT(*) FROM VOL V, TABLE(V.equipages) E GROUP BY V.num_vol, E.fonction;
SELECT V.num_vol, I.nom, (I.chiffre1 * I.chiffre2) as impact FROM VOL V, TABLE(V.indices) I;