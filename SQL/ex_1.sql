# Tuto en français https://www.sql-easy.com/fr/
# Tuto en anglais (la référence) https://www.sqlitetutorial.net


SELECT 1 + 1;

SELECT name FROM Person;

SELECT 
	name,
	death_year
FROM 
	Person p;

#Peut ecrire en ligne ou avec des retours, tout dépend de ce qu_on considere lisible.

SELECT * FROM Person;
#le * selectionne tout, ici dans la tabble Person.

SELECT 
	birth_year,
	death_year,
	name AS Historiens
FROM 
	Person p ;
#Le sellect vient toujours en premier. Ici selectionne les colonnes d une tabble. 


SELECT 
	birth_year,
	death_year,
	name Historiens
FROM 
	Person p ;

SELECT 
	name
FROM 
	Person AS P;

SELECT 
	name
FROM 
	Person p 
ORDER BY 
	name DESC ;

SELECT 
	name,
	birth_year 
FROM 
	Person p 
ORDER BY 
	name ASC,
	birth_year DESC ;

SELECT 
	name,
	birth_year 
FROM 
	Person p 
ORDER BY 
	1,
	2;

SELECT DISTINCT siege
FROM Institution i 
ORDER BY i.siege ;
#distinctt apres sellect permet d eviter les doublons. Ici je peux voir combien de siege differents il existe au total dans la tabble institution.

SELECT DISTINCT  
	siege,
	type
FROM 
	Institution
ORDER BY 
	siege ;
#orderby permet d avoir une liste organisee selon une logique croissante ou decroissante. Pour la version decroissante il faut ajouter_DESC a la fin de la requete.

SELECT * FROM Person WHERE nationality = 'français';

SELECT * FROM Person WHERE birth_year > 1800;

SELECT * FROM Person WHERE birth_year >= 1796;

SELECT * FROM Pursuit WHERE Pursuit.fk_occupation = 14 AND Pursuit.begin_year <= 2005;

SELECT * FROM Institution WHERE Type = 'Université' OR date_of_creation >= 1880;

SELECT * FROM Institution WHERE Type IN ('Université', 'Fondation');
SELECT * FROM Institution WHERE Type NOT IN ('Université', 'Fondation');

SELECT * FROM Person ORDER BY birth_year DESC LIMIT 3;

SELECT COUNT(*) FROM Institution;

SELECT COUNT(*) FROM Institution WHERE Type = 'Université';

SELECT MAX(birth_year), nationality FROM Person GROUP BY nationality;



#prochaine leçon n°18 du tuto FR : https://www.sql-easy.com/fr/lessons/18-nested/
