-- Gold Rate Calculator Database Schema
-- SQL queries for creating and managing gold rate data

-- ============================================
-- 1. CREATE TABLE
-- ============================================
-- Create a table to store gold rates by year

CREATE TABLE IF NOT EXISTS gold_rates (
    id INT PRIMARY KEY AUTO_INCREMENT,
    year INT NOT NULL UNIQUE,
    price DECIMAL(10, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'INR',
    unit VARCHAR(10) DEFAULT '10g',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_year (year)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================
-- 2. INSERT DATA
-- ============================================
-- Insert gold rate data

INSERT INTO gold_rates (year, price) VALUES
(2010, 18500.00),
(2011, 26400.00),
(2012, 31000.00),
(2013, 29500.00),
(2014, 27000.00),
(2015, 26000.00),
(2016, 29000.00),
(2017, 30000.00),
(2018, 32000.00),
(2019, 38000.00),
(2020, 50000.00),
(2021, 48000.00),
(2022, 52000.00),
(2023, 62000.00),
(2024, 70000.00)
ON DUPLICATE KEY UPDATE price = VALUES(price);

-- ============================================
-- 3. SELECT QUERIES
-- ============================================

-- Get all gold rates ordered by year
SELECT year, price, currency, unit 
FROM gold_rates 
ORDER BY year ASC;

-- Get gold rate for a specific year
SELECT year, price 
FROM gold_rates 
WHERE year = 2024;

-- Get gold rates within a date range
SELECT year, price 
FROM gold_rates 
WHERE year BETWEEN 2020 AND 2024 
ORDER BY year;

-- Get the latest gold rate (most recent year)
SELECT year, price 
FROM gold_rates 
ORDER BY year DESC 
LIMIT 1;

-- Get the oldest gold rate
SELECT year, price 
FROM gold_rates 
ORDER BY year ASC 
LIMIT 1;

-- Get average gold price across all years
SELECT AVG(price) AS average_price 
FROM gold_rates;

-- Get minimum and maximum gold prices
SELECT 
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    MIN(year) AS min_year,
    MAX(year) AS max_year
FROM gold_rates;

-- Get year-over-year price change
SELECT 
    year,
    price,
    LAG(price) OVER (ORDER BY year) AS previous_year_price,
    price - LAG(price) OVER (ORDER BY year) AS price_change,
    ROUND(((price - LAG(price) OVER (ORDER BY year)) / LAG(price) OVER (ORDER BY year)) * 100, 2) AS percentage_change
FROM gold_rates
ORDER BY year;

-- Get top 5 years with highest gold prices
SELECT year, price 
FROM gold_rates 
ORDER BY price DESC 
LIMIT 5;

-- Get top 5 years with lowest gold prices
SELECT year, price 
FROM gold_rates 
ORDER BY price ASC 
LIMIT 5;

-- ============================================
-- 4. CALCULATION QUERIES (for calculator logic)
-- ============================================

-- Calculate effective amount between two years
-- This query simulates the calculator's logic
SELECT 
    @source_year := 2020 AS source_year,
    @target_year := 2024 AS target_year,
    @amount := 100000 AS amount,
    @source_price := (SELECT price FROM gold_rates WHERE year = @source_year) AS source_price,
    @target_price := (SELECT price FROM gold_rates WHERE year = @target_year) AS target_price,
    @gold_units := (@amount / @source_price) AS gold_units,
    (@gold_units * @target_price) AS effective_amount,
    (@target_price / @source_price) AS multiplier;

-- Get price ratio between two years
SELECT 
    s.year AS source_year,
    s.price AS source_price,
    t.year AS target_year,
    t.price AS target_price,
    ROUND(t.price / s.price, 4) AS multiplier
FROM gold_rates s
CROSS JOIN gold_rates t
WHERE s.year = 2020 AND t.year = 2024;

-- ============================================
-- 5. UPDATE QUERIES
-- ============================================

-- Update gold rate for a specific year
UPDATE gold_rates 
SET price = 72000.00 
WHERE year = 2024;

-- Update multiple years
UPDATE gold_rates 
SET price = CASE 
    WHEN year = 2023 THEN 63000.00
    WHEN year = 2024 THEN 71000.00
END
WHERE year IN (2023, 2024);

-- ============================================
-- 6. DELETE QUERIES
-- ============================================

-- Delete a specific year's data
DELETE FROM gold_rates WHERE year = 2010;

-- Delete all data (use with caution!)
-- DELETE FROM gold_rates;

-- ============================================
-- 7. ANALYTICAL QUERIES
-- ============================================

-- Calculate price volatility (standard deviation)
SELECT 
    STDDEV(price) AS price_volatility,
    AVG(price) AS average_price
FROM gold_rates;

-- Get years with price increase/decrease
SELECT 
    year,
    price,
    CASE 
        WHEN price > LAG(price) OVER (ORDER BY year) THEN 'Increase'
        WHEN price < LAG(price) OVER (ORDER BY year) THEN 'Decrease'
        ELSE 'No Change'
    END AS trend
FROM gold_rates
ORDER BY year;

-- Get cumulative price growth
SELECT 
    year,
    price,
    SUM(price) OVER (ORDER BY year) AS cumulative_sum,
    AVG(price) OVER (ORDER BY year) AS running_average
FROM gold_rates
ORDER BY year;

-- ============================================
-- 8. SEARCH AND FILTER QUERIES
-- ============================================

-- Search for years with price above a threshold
SELECT year, price 
FROM gold_rates 
WHERE price > 50000 
ORDER BY year;

-- Search for years with price below a threshold
SELECT year, price 
FROM gold_rates 
WHERE price < 30000 
ORDER BY year;

-- Find years with price closest to a value
SELECT year, price, ABS(price - 50000) AS difference
FROM gold_rates
ORDER BY difference
LIMIT 1;

-- ============================================
-- 9. ADVANCED QUERIES
-- ============================================

-- Get price statistics grouped by decade
SELECT 
    FLOOR(year / 10) * 10 AS decade,
    COUNT(*) AS years_count,
    AVG(price) AS avg_price,
    MIN(price) AS min_price,
    MAX(price) AS max_price
FROM gold_rates
GROUP BY FLOOR(year / 10) * 10
ORDER BY decade;

-- Find the year with maximum price increase
SELECT 
    year,
    price,
    price - LAG(price) OVER (ORDER BY year) AS price_increase
FROM gold_rates
ORDER BY price_increase DESC
LIMIT 1;

-- Find the year with maximum price decrease
SELECT 
    year,
    price,
    price - LAG(price) OVER (ORDER BY year) AS price_decrease
FROM gold_rates
ORDER BY price_decrease ASC
LIMIT 1;

-- ============================================
-- 10. JSON EXPORT QUERY (for API/Data export)
-- ============================================

-- Export data as JSON format (MySQL 5.7.8+)
SELECT JSON_ARRAYAGG(
    JSON_OBJECT(
        'year', year,
        'price', price
    )
) AS gold_rates_json
FROM gold_rates
ORDER BY year;

-- ============================================
-- 11. BACKUP AND RESTORE
-- ============================================

-- Create backup table
CREATE TABLE gold_rates_backup AS SELECT * FROM gold_rates;

-- Restore from backup
-- INSERT INTO gold_rates SELECT * FROM gold_rates_backup;

