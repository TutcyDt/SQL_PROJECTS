-- The Beginning of Script
-- 1.0 Understanding the problem and requirements

--Data Collection and Extraction
--1.1 Using Airline_Dataset_db
--1.2 Create a Table airline_dataset_tb

DROP TABLE IF EXISTS 
airline_dataset_tb;

CREATE TABLE IF NOT EXISTS airline_dataset_tb (
    passenger_id VARCHAR(6) PRIMARY KEY,          -- IDs like AB1234, VARCHAR is safer than CHAR
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100),
    gender VARCHAR(10) NOT NULL CHECK (gender IN ('Male', 'Female', 'Other')),  -- optional check
    age SMALLINT NOT NULL CHECK (age > 0),        -- prevents negative ages
    nationality VARCHAR(100) NOT NULL,
    airport_name VARCHAR(200) NOT NULL,
    airport_country_code CHAR(2) NOT NULL,        -- ISO 2-letter country code
    country_name VARCHAR(200) NOT NULL,
    airport_continent CHAR(3) NOT NULL,           -- e.g., EU, AF, NA (2 chars enough)
    continents VARCHAR(100) NOT NULL,             -- if you store full continent name
    departure_date TEXT NOT NULL,                 -- import as TEXT first
    arrival_airport CHAR(3) NOT NULL,             -- IATA code (3 chars, e.g. JFK, LHR)
    pilot_name VARCHAR(100) NOT NULL,
    flight_status VARCHAR(25) NOT NULL CHECK (flight_status IN ('On Time', 'Delayed', 'Cancelled'))
);

--1.4 check table structure
SELECT * FROM airline_dataset_tb;

--1.5 Import Airline_Dataset_v3.csv from the input files into airline_dataset_tb
COPY airline_dataset_tb
FROM 'C:\ProgramData\MySQL\MySQL Server 8.0\Uploads\input_files\Airline_Dataset_v3.csv'
WITH (FORMAT CSV, HEADER);

-- 1.6 Convert The Departure Date Column from text to Date
ALTER TABLE airline_dataset_tb
ALTER COLUMN departure_date TYPE DATE
USING TO_DATE(departure_date, 'DD/MM/YYYY');

-- 1.7 Preview of data imported 
SELECT * 
FROM airline_dataset_tb
LIMIT 20;

-- 1.8 Confirm the Total no of rows imported using COUNT function
SELECT COUNT(*)
FROM airline_dataset_tb;   

-- DATA CLEANING AND PREPARATION
-- 1.8 Check the total no of rows with INVALID VALUES in each column of the table with COUNT Statement. 

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE passenger_id IN ('0', '-','*', NULL);

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE first_name IN ('0', '-','*', NULL);

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE last_name IN ('0', '-','*', NULL);

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE gender IN ('0', '-','*', NULL);

--The ‘WHERE’ Clause condition to filter the Age column is different because of the data type
SELECT COUNT(*)
FROM airline_dataset_tb
WHERE age IN (0 - NULL);

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE nationality IN ('0', '-','*', NULL);

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE airport_name IN ('0', '-','*', NULL);

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE airport_country_code IN ('0', '-','*', NULL);

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE country_name IN ('0', '-','*', NULL);

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE airport_continent IN ('0', '-','*', NULL);

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE continents IN ('0', '-','*', NULL);

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE departure_date IS NULL;

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE arrival_airport  IN ('0', '-','*', NULL);

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE pilot_name IN ('0', '-','*', NULL);

SELECT COUNT(*)
FROM airline_dataset_tb
WHERE flight_status  IN ('0', '-','*', NULL);

/* 1.9 From each column check for Invalid Values, it was discovered that the Column Named ‘arrival_airport has 881 Invalid Values. Preview the table to confirm the presence of invalid values in arrival_airport column before deletion Using 2 SELECT STATEMENTS*/
SELECT passenger_id, first_name, airport_name, arrival_airport
FROM airline_dataset_tb
WHERE arrival_airport IN ('0', '-','*', NULL)
ORDER BY arrival_airport DESC
LIMIT 50;

--1.10 Data cleaning of the table by initiating START TRANSACTION, DELETE AND COMMIT STATEMENTS
START TRANSACTION;

-- Deletion of invalid Data
DELETE FROM airline_dataset_tb
WHERE arrival_airport IN ('0', '-','*', NULL);

-- Confirming deletion by figures
SELECT COUNT(*)
FROM airline_dataset_tb;
-- Figures after deleting 97738 i.e .98619 - 881 = 97738 this is correct!

-- A peek into the Airline Dataset table to confirm that the Invalid Values have been DELETED
SELECT passenger_id, first_name, airport_name, arrival_airport
FROM airline_dataset_tb
WHERE arrival_airport  IN ('0', '-','*', NULL)
ORDER BY arrival_airport DESC
LIMIT 50;

-- No rows with Invalid Data 
 
-- COMMIT to make deletion permanent
COMMIT;

-- Confirm COMMIT by COUNT 
SELECT COUNT(*)
FROM airline_dataset_tb;
-- figures after COMMIT STATEMENT  97738 is valid

--1.11 DATA EXPLORATION AND ANALYSIS
-- Create a VIEW TABLE for Data Exploration and Analysis
CREATE VIEW airline_dataset_vw AS (
SELECT passenger_id,
first_name,
last_name,
gender,
age,
nationality,
airport_name,
country_name,
continents,
departure_date,
EXTRACT(YEAR FROM departure_date) AS year,
EXTRACT(MONTH FROM departure_date) AS month,
EXTRACT(DAY FROM departure_date) AS day,
TO_CHAR(departure_date, 'Day') AS weekday,
arrival_airport,
pilot_name,
flight_status
FROM airline_dataset_tb
);

-- View-Table Created  
-- Displaying the structure and content of the new VIEW TABLE created
SELECT *
FROM airline_dataset_vw
LIMIT 10;

-- 1.12 AIRLINE DATA EXPLORATORY ANALYSIS 
-- Year of Data Coverage
--Flight routes & airports
--Passenger demographics
--Time trend
--Performance (status, pilots)

-- (a) Years under review of flight operations in the data
SELECT DISTINCT year
FROM airline_dataset_vw
ORDER BY year;

-- (b) Top Ten Nationalities flying
SELECT nationality, COUNT(*) AS total_passengers
FROM airline_dataset_vw
GROUP BY nationality
ORDER BY total_passengers DESC
LIMIT 10;

-- (c) Average Passenger Age by Country
SELECT country_name, ROUND(AVG(age),1) AS avg_age
FROM airline_dataset_vw
GROUP BY country_name
ORDER BY avg_age DESC
LIMIT 10;

-- (d)Top Flight Destinations (by arrival airport)
SELECT arrival_airport, COUNT(*) AS total_flights
FROM airline_dataset_vw
GROUP BY arrival_airport
ORDER BY total_flights DESC
LIMIT 10;

-- (e) Flights across continents
SELECT continents, COUNT(*) AS total_flights
FROM airline_dataset_vw
GROUP BY continents
ORDER BY total_flights DESC;

-- (f) Flights per year
SELECT year, COUNT(*) AS total_flights
FROM airline_dataset_vw
GROUP BY year
ORDER BY year;

-- (g) Flights per month during the year
SELECT month, COUNT(*) AS total_flights
FROM airline_dataset_vw
GROUP BY month
ORDER BY total_flights ;

-- (h) Topmost Weekday Flights
SELECT weekday, COUNT(*) AS total_flights
FROM airline_dataset_vw
GROUP BY weekday
ORDER BY total_flights DESC;

-- (i) Flight Status Distribution
SELECT flight_status, COUNT(*) AS total
FROM airline_dataset_vw
GROUP BY flight_status
ORDER BY total DESC;

-- (j) Flights by pilot
SELECT pilot_name, COUNT(*) AS total_flights
FROM airline_dataset_vw
GROUP BY pilot_name
ORDER BY total_flights DESC
LIMIT 10;

-- (k) Top nationalities per destination (arrival airport)
SELECT arrival_airport, nationality, COUNT(*) AS passenger_count
FROM airline_dataset_vw
GROUP BY arrival_airport, nationality
ORDER BY arrival_airport, passenger_count DESC;

-- (l) Gender distribution of passengers 
SELECT gender, COUNT(*) AS total_passengers
FROM airline_dataset_vw
GROUP BY gender
ORDER BY total_passengers DESC;

-- (m) Gender distribution of passengers and percentages(%)
SELECT gender, 
       COUNT(*) AS total_passengers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM airline_dataset_vw
GROUP BY gender
ORDER BY total_passengers DESC;

--(o) List and Total Count of  Airports used
SELECT DISTINCT airport_name
FROM airline_dataset_vw;


-- End of Script










































