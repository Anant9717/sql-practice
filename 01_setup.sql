-- Day 1: Global Superstore setup and validation (MySQL)

CREATE DATABASE IF NOT EXISTS practice;
USE practice;

DROP TABLE IF EXISTS global_superstore;
CREATE TABLE global_superstore (
  row_id         INT PRIMARY KEY,
  order_id       VARCHAR(20),
  order_date     DATE,
  ship_date      DATE,
  ship_mode      VARCHAR(20),
  customer_id    VARCHAR(15),
  customer_name  VARCHAR(50),
  segment        VARCHAR(20),
  city           VARCHAR(60),
  state          VARCHAR(60),
  country        VARCHAR(60),
  postal_code    VARCHAR(10),
  market         VARCHAR(10),
  region         VARCHAR(20),
  product_id     VARCHAR(20),
  category       VARCHAR(20),
  sub_category   VARCHAR(20),
  product_name   VARCHAR(200),
  sales          DECIMAL(12,4),
  quantity       INT,
  discount       DECIMAL(4,3),
  profit         DECIMAL(12,4),
  shipping_cost  DECIMAL(10,2),
  order_priority VARCHAR(10)
);

-- Change the path to where you saved the CSV (use forward slashes)
SET GLOBAL local_infile = 1;
LOAD DATA LOCAL INFILE 'C:/sql-practice/global_superstore.csv'
INTO TABLE global_superstore
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(row_id, order_id, order_date, ship_date, ship_mode, customer_id, customer_name,
 segment, city, state, country, @postal_code, market, region, product_id,
 category, sub_category, product_name, sales, quantity, discount, profit,
 shipping_cost, order_priority)
SET postal_code = NULLIF(@postal_code, '');

-- Validation checks (expected values in comments)
SELECT COUNT(*) AS total_rows FROM global_superstore;                 -- 51290
SELECT MIN(order_date), MAX(order_date) FROM global_superstore;       -- 2011-01-01, 2014-12-31
SELECT ROUND(SUM(sales), 2)  AS total_sales,                          -- 12642501.91
       ROUND(SUM(profit), 2) AS total_profit                          -- 1467457.29
FROM global_superstore;
SELECT COUNT(DISTINCT country) AS countries FROM global_superstore;   -- 147
SELECT COUNT(*) AS missing_dates FROM global_superstore
WHERE order_date IS NULL OR ship_date IS NULL;                         -- 0
