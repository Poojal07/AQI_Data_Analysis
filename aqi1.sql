CREATE DATABASE IF NOT EXISTS aqi_db;
USE aqi_db;

CREATE TABLE raw_aqii (
    City VARCHAR(50) NOT NULL,
    Date DATE NOT NULL,
    `PM2_5` DOUBLE NULL,
    PM10 DOUBLE NULL,
    NO DOUBLE NULL,
    NO2 DOUBLE NULL,
    NOx DOUBLE NULL,
    NH3 DOUBLE NULL,
    CO DOUBLE NULL,
    SO2 DOUBLE NULL,
    O3 DOUBLE NULL,
    Benzene DOUBLE NULL,
    Toluene DOUBLE NULL,
    Xylene DOUBLE NULL,
    AQI DOUBLE NULL,
    AQI_Bucket VARCHAR(20) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DESCRIBE raw_aqi_city_day;
SHOW CREATE TABLE raw_aqi_city_day;

SHOW TABLES;
DESCRIBE city_day_cleaned;
SELECT * FROM city_day_cleaned LIMIT 5;

CREATE TABLE city_month_aqi AS
SELECT
    City,
    DATE_FORMAT(Date, '%Y-%m') AS YearMonth,
    AVG(AQI) AS Monthly_AQI
FROM city_day_cleaned
GROUP BY City, DATE_FORMAT(Date, '%Y-%m');

SELECT
    d.City,
    d.Date,
    d.AQI,
    m.Monthly_AQI
FROM city_day_cleaned d
JOIN city_month_aqi m
  ON d.City = m.City
 AND DATE_FORMAT(d.Date, '%Y-%m') = m.YearMonth;
 
SELECT ROUND(AVG(AQI),2) AS national_avg_aqi
FROM city_day_cleaned;

SELECT
    City,
    ROUND(AVG(AQI),2) AS city_avg_aqi
FROM city_day_cleaned
GROUP BY City
HAVING AVG(AQI) >
       (SELECT AVG(AQI) FROM city_day_cleaned);
       
SELECT
    City,
    YEAR(Date) AS Year,
    ROUND(AVG(AQI),2)
 AS Yearly_AQI,
    RANK() OVER (
        PARTITION BY YEAR(Date)
        ORDER BY AVG(AQI) DESC
    ) AS AQI_Rank
FROM city_day_cleaned
GROUP BY City, YEAR(Date);

SELECT
    City,
    Date,
    AQI,
    AVG(AQI) OVER (
        PARTITION BY City
        ORDER BY Date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS AQI_7d_MA
FROM city_day_cleaned
ORDER BY City, Date;

CREATE TABLE IF NOT EXISTS city_year_aqi AS
SELECT
    City,
    YEAR(Date) AS Year,
    AVG(AQI) AS Avg_AQI,
    MIN(AQI) AS Min_AQI,
    MAX(AQI) AS Max_AQI
FROM city_day_cleaned
GROUP BY City, YEAR(Date);

TRUNCATE TABLE city_year_aqi;

INSERT INTO city_year_aqi (City, Year, Avg_AQI, Min_AQI, Max_AQI)
SELECT
    City,
    YEAR(Date) AS Year,
    AVG(AQI) AS Avg_AQI,
    MIN(AQI) AS Min_AQI,
    MAX(AQI) AS Max_AQI
FROM city_day_cleaned
GROUP BY City, YEAR(Date);













