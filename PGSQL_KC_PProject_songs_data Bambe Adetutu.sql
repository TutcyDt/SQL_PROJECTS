
-- THE BEGINNING OF SCRIPT

-- UNDERSTANDING THE PROBLEM AND REQUIREMENTS FROM SONGS_DB

-- DATA COLLECTION AND EXTRACTION
-- 1.0 Use SONGS_DB and create a table

-- 2.0 Checking if the table exists and drop table
DROP TABLE IF EXISTS songs_tb;


-- 3.0 Creating the table

CREATE TABLE IF NOT EXISTS songs_tb(
song_id INT PRIMARY KEY NOT NULL,
title VARCHAR(200),
artist VARCHAR(300),
album VARCHAR(150),
year_released SMALLINT, 
duration FLOAT8,
tempo FLOAT8,
loudness FLOAT8
);

-- 4.0 Checking table structure
SELECT * FROM songs_tb;


-- 5.0 Import data into table from dbin_songs_data_v2.csv
COPY  songs_tb
FROM 'C:\ProgramData\MySQL\MySQL Server 8.0\Uploads\input_files\dbin_songs_data_v2.csv'
WITH (FORMAT CSV, HEADER);


-- 6.0 Confirm the table design and import of the table data
SELECT * 
FROM songs_tb
LIMIT 10;

-- 7.0 Displaying the total number of records imported into the table
SELECT COUNT(*)
FROM songs_tb;


-- DATA CLEANING, PREPARATION AND EXPLORATION


-- 8.0 Retrieving the year range in the Song table
SELECT MIN(year_released), MAX(year_released)
FROM songs_tb;


-- 9.0 Years with zero values are invalid data, this need to be cleaned
--  analyzed, and deleted

-- 9.1 Analyzing the distinct year of songs
SELECT DISTINCT year_released
FROM songs_tb
ORDER BY year_released;


-- 9.2 Counting the songs with years having zero values
SELECT COUNT(*) 
FROM songs_tb
WHERE year_released = 0;


-- 9.3 Use the SELECT command to retrieve the right record
SELECT * 
FROM songs_tb
WHERE year_released = 0
LIMIT 20;

/* 9.4 When the records are confirmed, implement the delete
   command by copying the 'WHERE' clause line and NOT type */
   
--START TRANSACTION;

-- Lets accidentally delete the entire records of the songs_tb
-- DELETE FROM songs_tb;

-- Confirming the entire record deletion
-- SELECT COUNT(*) FROM songs_tb;

-- Undoing the accidental deletion
-- ROLLBACK;

-- Confirming the reversal of the entire deletion of records
-- SELECT COUNT(*) FROM songs_tb;

-- Deleting the appropriate invalid records as regards zero-year-released

START TRANSACTION;

DELETE 
FROM songs_tb
WHERE year_released = 0;


-- 9.5 Confirm that the actual records were deleted
SELECT COUNT(*) FROM songs_tb;
-- 10,000 - 5,309 = 4,691 which is correct.


-- 9.6 Finally confirm that the remaining records are correct.
SELECT DISTINCT year_released 
FROM songs_tb
ORDER BY year_released;

 
 -- 9.7 Make the deletion permanent
 COMMIT;
 

/* NOTE: DELETE REMOVES ROWS, NOT COLUMNS. 
  WARNING: NOT INCLUDING THE 'WHERE' CLAUSE MEANS ALL 
           ROWS WILL BE DELETED */
		   
SELECT *
FROM songs_tb;
-- 10.1 Retrieving the Tempo range in the Songs Table
SELECT MIN(tempo), MAX(tempo)
FROM songs_tb;


-- Tempo of a song MUST always be a POSITIVE value.
-- 10.2 Counting the Songs with tempo > 0
SELECT COUNT(*) FROM songs_tb
WHERE tempo >= 0;


-- 10.3 Use the SELECT command to retrieve the invalid values of tempo
SELECT * 
FROM songs_tb
WHERE tempo <= 0;

/* 10.4 When the records are confirmed, implement the delete
   command by copying the 'WHERE' line and NOT type */
START TRANSACTION;

DELETE
FROM songs_tb
WHERE tempo <= 0;


-- 10.5 Confirm that the actual records were deleted
SELECT COUNT(*) FROM songs_tb;

-- 4,691 - 12 = 4,679 which is correct.


-- 10.6 Finally confirm that the remaining records are correct.
SELECT MIN(tempo), MAX(tempo)
FROM songs_tb;

-- 10.7 Make the deletion permanent by Committing the transaction
 COMMIT;
 

-- 11.0  Song Duration must not be negative, retrieving the Song Duration range in the Song table
SELECT MIN(duration), MAX(duration)
FROM songs_tb;

-- Confirming The Song Duration is from 7s to about 16mins which is OK.
-- No NEED to delete any RECORD!


-- 12.0 Retrieving the Loudness range in the Song table
SELECT MIN(loudness), MAX(loudness)
FROM songs_tb;


-- Loudness of a song MUST always be a NEGATIVE value.
-- 12.1 Counting the songs with loudness >= 0
SELECT COUNT(*) FROM songs_tb
WHERE loudness >= 0;


-- 12.2 Use the SELECT command to retrieve the invalid record
SELECT * 
FROM songs_tb
WHERE loudness >= 0;


/* 12.3 When the records are confirmed, implement the delete
   command by copying the 'WHERE' line and NOT type */
START TRANSACTION;

DELETE 
FROM songs_tb
WHERE loudness >= 0;


-- 12.4 Confirm that the actual records were deleted
SELECT COUNT(*) FROM songs_tb;

-- 4,679 - 5 = 4,674 which is correct.

COMMIT;

-- 12.5 Finally confirm that the remaining records are correct.
-- Confirming the loudness values are correct.
SELECT MIN(loudness), MAX(loudness)
FROM songs_tb;

START TRANSACTION;
--12.6 EFFECT ALL THE CHANGES THUS FAR
COMMIT;

-- FURTHER ANALYSIS USING MORE AGGREGATION AND VISUALIZATION

-- 13.0 Analysing yearly release of Songs by number
SELECT year_released, count(song_id) AS no_of_songs
FROM songs_tb
GROUP BY year_released;
--ORDER BY no_of_songs DESC;


--13.1 Analyzing 20 highest yearly release of Songs by number use Graph Visualization
SELECT year_released, count(song_id) AS no_of_songs
FROM songs_tb
GROUP BY year_released
ORDER BY no_of_songs DESC 
LIMIT 20;


-- 13.1 Analyzing 20 lowest yearly release of songs by number use Graph Visualization
SELECT year_released, count(song_id) AS no_of_songs
FROM songs_tb
GROUP BY year_released
ORDER BY no_of_songs
LIMIT 20;


-- 14.0 Analysing Average tempo based on year released
SELECT year_released, AVG(tempo) average_tempo
FROM songs_tb
GROUP BY year_released
ORDER BY average_tempo DESC;


-- 14.1 Analyzing Average Tempo of Songs over 10 years based using Graph Visualization
SELECT year_released, AVG(tempo) average_tempo
FROM songs_tb
GROUP BY year_released
ORDER BY average_tempo DESC
LIMIT 10;


-- 15.0 Visualizing the loudness over the years
SELECT year_released, loudness
FROM songs_tb
ORDER BY loudness DESC;

-- 15.1 Analyzing loudest songs over 25 years with visualization
SELECT year_released, max(loudness) loudest_song 
FROM songs_tb
GROUP BY year_released
ORDER BY loudest_song
LIMIT 25;

-- 15.1 Analyzing Top 10 song Artist _ Use Visualization
SELECT year_released, MAX(artist)top_artist 
FROM songs_tb
GROUP BY year_released
ORDER BY top_artist DESC
Limit 10;

-- 15.1 Analyzing songs released in specific years(70s - 2000)
SELECT song_id, year_released, title, artist  
FROM songs_tb
WHERE year_released BETWEEN '1970' AND '2000'
GROUP BY song_id
ORDER BY year_released ;

--289 songs

-- 15.1 Analyzing top 10 artist with higest release of albums
SELECT artist , COUNT(album) total_album
FROM songs_tb 
GROUP BY artist
ORDER BY total_album DESC
LIMIT 10;





-- 16.0 Analyzing how the average loudness changed over time
SELECT year_released, AVG(loudness)
FROM songs_tb
GROUP BY year_released
ORDER BY year_released;

-- Comment on the changes you saw regarding the changes in loudness over time
/* From the data trend, it can be seen that the loudness increased as the years went by.
The possible explanation is development in technology, which brought about the development and
creation of sophisticated musical instruments that produce louder and better quality sound
*/
