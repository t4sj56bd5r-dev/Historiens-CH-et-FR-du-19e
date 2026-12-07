-- Réunir les données suisses et françaises
DROP TABLE IF EXISTS import_person;

CREATE TABLE import_person AS
SELECT person_uri, year, gender_label, gender_uri
FROM import_person_swiss

UNION ALL

SELECT person_uri, year, gender_label, gender_uri
FROM import_person_french;

-- explore first rows, all columns\
SELECT *\
FROM import_person\
LIMIT 10;\
\
\
-- explore first rows, just year column\
SELECT year\
FROM import_person\
LIMIT 10;\
\
\
\
-- observe if a person has many rows\
SELECT person_uri, COUNT(*) as num\
FROM import_person\
GROUP BY person_uri\
ORDER BY num DESC\
LIMIT 10;\
\
\
\
-- Create person table\
--DROP TABLE person;\
CREATE TABLE person (pk_person INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,\
label TEXT,\
birth_year INTEGER,\
gender TEXT,\
definition TEXT,\
notes TEXT,\
dbpedia_uri TEXT,\
wikidata_uri TEXT);\
\
--DROP INDEX idx_person;\
CREATE UNIQUE INDEX idx_person ON person(wikidata_uri);\
\
\
/*\
 * !!! After creating a new table refresh the connection \
 * to the database or close and reopen it \
 * in order to see the new table\
 */\
\
\
-- prepare data import from the import table\
SELECT DISTINCT person_uri , MIN("year"), MIN(gender_label)\
FROM import_person\
GROUP BY person_uri\
LIMIT 10;\
\
-- import the data to the person table
INSERT INTO person (wikidata_uri, birth_year, gender)
SELECT DISTINCT person_uri , MIN("year"), MIN(gender_label)
FROM import_person
GROUP BY person_uri;


-- inspect in DBeaver GUI or here\
SELECT pk_person, birth_year, gender, wikidata_uri \
FROM person\
LIMIT 10;\
\
\
-- number of unique persons\
SELECT COUNT(*)\
FROM person;\
\
-- test if really unique\
SELECT COUNT(*) num, wikidata_uri \
FROM person\
group by wikidata_uri \
having COUNT (*) > 1\
order by num desc;\
\
-- group by gender\
SELECT gender, count(*) as num\
FROM person\
GROUP BY gender\
ORDER BY num DESC;\
\
\
\
/*\
 * LABELS\
 */\
\
SELECT *\
FROM person_label\
LIMIT 10;\
\
--DROP INDEX idx_person_label;\
CREATE UNIQUE INDEX idx_person_label ON person_label(person_uri, person_label);\
\
\
-- no person with two labels\
SELECT COUNT(*), person_uri\
FROM person_label\
GROUP BY person_uri \
having count(*) > 1;\
\
-- persons without label\
SELECT COUNT(*)\
FROM person p \
   LEFT JOIN person_label pl \
   		ON pl.person_uri = p.wikidata_uri \
WHERE pl.person_label IS NULL;\
\
\
-- add the labels where they exist\
UPDATE person SET label = pl.person_label\
FROM person_label pl \
WHERE pl.person_uri = wikidata_uri\
AND pl.person_label IS NOT NULL;\
\
\
-- inspect persons\
SELECT *\
FROM person \
LIMIT 10;\
\
-- sans label\
SELECT COUNT(*)\
FROM person \
WHERE label IS NULL;\
\
\
\
/*\
 * Data analysis\
 */\
\
-- query for analysis of birth date and gender\
\
SELECT wikidata_uri, label, birth_year, gender\
FROM person\
WHERE length(gender) > 1\
--ORDER BY birth_year DESC\
ORDER BY gender ASC\
--LIMIT 10\
;\
\
--cleaned up: FINAL QUERY for DATA EXPORT\
SELECT wikidata_uri, label, birth_year, gender\
FROM person\
WHERE length(gender) > 1\
ORDER BY gender ASC\
;}

SELECT name
FROM sqlite_master
WHERE type = 'table'
ORDER BY name;

SELECT COUNT(*)
FROM import_person;

-- Create person table
CREATE TABLE person (
    pk_person INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    label TEXT,
    birth_year INTEGER,
    gender TEXT,
    definition TEXT,
    notes TEXT,
    dbpedia_uri TEXT,
    wikidata_uri TEXT
);

# requete wikidata historiens français
# pour historiens suisses, remplacer Q142 par Q39
PREFIX wd: <http://www.wikidata.org/entity/>
PREFIX wdt: <http://www.wikidata.org/prop/direct/>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>

SELECT DISTINCT
    (?item AS ?person_uri)
    ?year
    ?gender_label
    ?gender_uri

WHERE {
    ?item wdt:P27 wd:Q142.

    {
        ?item wdt:P106 wd:Q201788.
    }
    UNION
    {
        ?item wdt:P101 wd:Q309.
    }
    UNION
    {
        ?item wdt:P106 wd:Q1595570.
    }

    ?item wdt:P31 wd:Q5;
          wdt:P569 ?birthDate.

    BIND(YEAR(?birthDate) AS ?year)

    FILTER(?year > 1650 && ?year < 1990)

    OPTIONAL {
        ?item wdt:P21 ?gender_uri.
        ?gender_uri rdfs:label ?gender_label.
        FILTER(LANG(?gender_label) = "en")
    }
}
ORDER BY ?item


SELECT COUNT(*)
FROM person;

SELECT pk_person, birth_year, gender, wikidata_uri
FROM person
LIMIT 10;

SELECT COUNT(*) AS num, wikidata_uri
FROM person
GROUP BY wikidata_uri
HAVING COUNT(*) > 1
ORDER BY num DESC;

SELECT gender, COUNT(*) AS num
FROM person
GROUP BY gender
ORDER BY num DESC;

SELECT wikidata_uri
FROM person
LIMIT 5;

SELECT COUNT(DISTINCT wikidata_uri)
FROM person
WHERE wikidata_uri IS NOT NULL;

SELECT wikidata_uri
FROM person
WHERE wikidata_uri IS NOT NULL
ORDER BY wikidata_uri
LIMIT 100;

SELECT '<' || wikidata_uri || '>'
FROM person
WHERE wikidata_uri IS NOT NULL
ORDER BY wikidata_uri
LIMIT 100;

SELECT
    REPLACE(wikidata_uri, 'http://www.wikidata.org/entity/', 'wd:')
FROM person
WHERE wikidata_uri IN (
    SELECT DISTINCT person_uri
    FROM import_person_swiss
)
ORDER BY wikidata_uri
LIMIT 100;

SELECT *
FROM person_label_swiss
LIMIT 10;


SELECT *
FROM person_label_french
LIMIT 10;

CREATE TABLE person_label AS
SELECT person, personLabel
FROM person_label_swiss
UNION
SELECT person, personLabel
FROM person_label_french;

SELECT COUNT(*) AS nombre_de_noms
FROM person_label;

UPDATE person
SET label = (
    SELECT personLabel
    FROM person_label
    WHERE person_label.person = 'http://www.wikidata.org/entity/' ||
          substr(person.wikidata_uri, instr(person.wikidata_uri, 'Q'))
)
WHERE EXISTS (
    SELECT 1
    FROM person_label
    WHERE person_label.person = 'http://www.wikidata.org/entity/' ||
          substr(person.wikidata_uri, instr(person.wikidata_uri, 'Q'))
);

SELECT COUNT(*) AS nombre_de_personnes_avec_nom
FROM person
WHERE label IS NOT NULL;

SELECT label, wikidata_uri, birth_year, gender
FROM person
WHERE label IS NOT NULL
LIMIT 10;

SELECT COUNT(*)
FROM person;

SELECT COUNT(*)
FROM person_label_swiss;

SELECT
    REPLACE(person, 'http://www.wikidata.org/entity/', 'wd:')
FROM person_label_swiss;

SELECT *
FROM birth_place_swiss
LIMIT 10;


SELECT *
FROM birth_place_french
LIMIT 10;

CREATE TABLE birth_place AS
SELECT person, birthPlace, birthPlaceLabel
FROM birth_place_swiss
UNION
SELECT person, birthPlace, birthPlaceLabel
FROM birth_place_french;

SELECT COUNT(*) AS nombre_de_lignes
FROM birth_place;

SELECT COUNT(DISTINCT person) AS nombre_de_personnes
FROM birth_place;

SELECT
    REPLACE(person, 'http://www.wikidata.org/entity/', 'wd:')
FROM person_label;

SELECT COUNT(DISTINCT birthPlace) AS nombre_de_lieux
FROM birth_place;

SELECT DISTINCT
    REPLACE(birthPlace,
            'http://www.wikidata.org/entity/',
            'wd:')
SELECT DISTINCT birthPlace
FROM birth_place
ORDER BY birthPlace;

SELECT DISTINCT
    'wd:' || substr(birthPlace, instr(birthPlace, 'Q'))
FROM birth_place
ORDER BY birthPlace;

SELECT *
FROM birth_place_coordinates
LIMIT 10;

SELECT COUNT(*) AS nombre_de_coordonnees
FROM birth_place_coordinates
WHERE coordinates IS NOT NULL
  AND coordinates <> '';

SELECT name
FROM sqlite_master
WHERE type = 'table'
AND name = 'geo_place';

CREATE TABLE geo_place (
    pk_geo_place INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    label TEXT,
    latitude REAL,
    longitude REAL,
    wikidata_uri TEXT
);

SELECT birthPlace, birthPlaceLabel, coordinates
FROM birth_place_coordinates
LIMIT 5;

INSERT INTO geo_place (label, latitude, longitude, wikidata_uri)
SELECT
    birthPlaceLabel,
    CAST(
        substr(
            coordinates,
            instr(coordinates, ' ') + 1,
            length(coordinates) - instr(coordinates, ' ') - 1
        ) AS REAL
    ),
    CAST(
        substr(
            coordinates,
            7,
            instr(coordinates, ' ') - 7
        ) AS REAL
    ),
    birthPlace
FROM birth_place_coordinates
WHERE coordinates IS NOT NULL
  AND coordinates <> '';

SELECT COUNT(*) AS nombre_de_lieux
FROM geo_place;

SELECT label, latitude, longitude, wikidata_uri
FROM geo_place
LIMIT 10;


/*
============================================================
BILAN DU PROJET : HISTORIENS ET LIEUX DE NAISSANCE
============================================================

1. PERSONNES
------------
Table : person
- 11 246 personnes enregistrées.
- Identifiants Wikidata (wikidata_uri).
- Noms récupérés pour 199 historiens suisses et français.
- Les noms sont intégrés dans la colonne label.

Table : person_label
- 199 noms uniques réunis depuis les tables :
  person_label_swiss et person_label_french.

2. LIEUX DE NAISSANCE
--------------------
Table : birth_place
- 140 associations entre historiens et lieux de naissance.
- 140 historiens distincts concernés.
- 105 lieux de naissance distincts.

Tables sources :
- birth_place_swiss
- birth_place_french

3. COORDONNEES GEOGRAPHIQUES
----------------------------
Table : birth_place_coordinates
- 105 lieux avec coordonnées géographiques disponibles.
- Coordonnées récupérées depuis Wikidata (propriété P625).
- Format d'origine : Point(longitude latitude).

Table : geo_place
- 105 lieux enregistrés.
- Colonnes :
    pk_geo_place
    label
    latitude
    longitude
    wikidata_uri

Les coordonnées ont été séparées et réorganisées
pour stocker la latitude et la longitude dans
les colonnes correspondantes.

============================================================
FIN DU BILAN
============================================================
*/

