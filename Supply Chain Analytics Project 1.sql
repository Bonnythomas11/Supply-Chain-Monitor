CREATE DATABASE supply_chain_analytics;
USE supply_chain_analytics;
SELECT DATABASE();
CREATE TABLE suppliers (
    supplier_id VARCHAR(50) PRIMARY KEY,
    supplier_name VARCHAR(255) NOT NULL,
    location VARCHAR(100),
    rating DECIMAL(3,2)
);
DESCRIBE suppliers;
CREATE TABLE calendar (
    date DATE PRIMARY KEY,
    year INT NOT NULL,
    quarter INT NOT NULL,
    month INT NOT NULL,
    week INT NOT NULL,
    day INT NOT NULL,
    day_of_week VARCHAR(20) NOT NULL
);
CREATE TABLE sales_forecast (
    date DATE NOT NULL,
    sku VARCHAR(50) NOT NULL,
    historical_demand INT,
    forecasted_demand INT
);

CREATE TABLE production (
    production_id VARCHAR(50) PRIMARY KEY,
    date DATE NOT NULL,
    sku VARCHAR(50) NOT NULL,
    output_quantity INT NOT NULL,
    downtime_hours DECIMAL(10,2),
    downtime_reason VARCHAR(255)
);


CREATE TABLE inventory (
    sku VARCHAR(50) NOT NULL,
    warehouse_id VARCHAR(50) NOT NULL,
    supplier_id VARCHAR(50) NOT NULL,
    current_stock INT NOT NULL,
    reorder_level INT NOT NULL
);


CREATE TABLE purchase_orders (
    purchase_order_id VARCHAR(50) PRIMARY KEY,
    order_date DATE NOT NULL,
    sku VARCHAR(50) NOT NULL,
    supplier_id VARCHAR(50) NOT NULL,
    quantity INT NOT NULL,
    promised_delivery_date DATE,
    actual_delivery_date DATE
);

CREATE TABLE logistics (
    shipment_id VARCHAR(50) PRIMARY KEY,
    purchase_order_id VARCHAR(50) NOT NULL,
    transport_mode VARCHAR(50),
    shipment_cost DECIMAL(15,2),
    transit_delay_days INT
);



DESCRIBE suppliers;
select * from supply_chain_analytics.suppliers;
SELECT supplier_name, rating
FROM suppliers;
SELECT *
FROM suppliers
WHERE rating > 4;
SELECT *
FROM suppliers
WHERE location = 'Seattle';

SELECT *
FROM suppliers
WHERE rating > 4
AND location = 'Seattle';

SELECT *
FROM suppliers
WHERE location = 'Seattle'
OR location = 'Chicago';

SELECT *
FROM suppliers
ORDER BY rating DESC;

SELECT *
FROM suppliers
LIMIT 5;

SELECT COUNT(*)
FROM suppliers;

SELECT AVG(rating)
FROM suppliers;

SELECT 
    MIN(rating),
    MAX(rating)
FROM suppliers;

SELECT 
    AVG(rating) AS average_rating
FROM suppliers;


SELECT 
    location,
    COUNT(*) AS supplier_count
FROM suppliers
GROUP BY location;

SELECT
    location,
    AVG(rating) AS average_rating
FROM suppliers
GROUP BY location;


SELECT
    location,
    COUNT(*) AS supplier_count,
    AVG(rating) AS average_rating,
    MIN(rating) AS lowest_rating,
    MAX(rating) AS highest_rating
FROM suppliers
GROUP BY location;

SELECT
    location,
    AVG(rating) AS average_rating
FROM suppliers
GROUP BY location
ORDER BY average_rating DESC;

SELECT
    location,
    AVG(rating) AS average_rating
FROM suppliers
GROUP BY location
HAVING AVG(rating) > 4;

SELECT DISTINCT location
FROM suppliers;

SELECT COUNT(DISTINCT location)
FROM suppliers;

SELECT *
FROM suppliers
WHERE location IN ('Seattle', 'Chicago');


SELECT *
FROM suppliers
WHERE rating BETWEEN 3 AND 4;

SELECT *
FROM suppliers
WHERE supplier_name LIKE 'Supplier_1%';

SELECT *
FROM suppliers
WHERE rating IS NULL;

SELECT *
FROM suppliers
WHERE rating IS NOT NULL;

SELECT
    supplier_name,
    IFNULL(rating, 0) AS Clean_Rating 
FROM suppliers;

SELECT
    supplier_id,
    COUNT(*) AS duplicate_count
FROM suppliers
GROUP BY supplier_id
HAVING COUNT(*) > 1;

SELECT
    TRIM(location) AS cleaned_location
FROM suppliers;

SELECT
    UPPER(location) AS upper_location,
    LOWER(location) AS lower_location
FROM suppliers;

SELECT
    supplier_name,
    LENGTH(supplier_name)
FROM suppliers;


SELECT
    supplier_name,
    rating,
    CASE
        WHEN rating >= 4 THEN 'Excellent'
        WHEN rating >= 3 THEN 'Average'
        ELSE 'Poor'
    END AS supplier_category
FROM suppliers;

USE supply_chain_analytics;

SELECT *
FROM supply_chain_analytics.suppliers s ;
SELECT
    supplier_name,
    rating,
    rating * 20 AS rating_percentage
FROM suppliers;
SELECT
    purchase_order_id,
    promised_delivery_date,
    actual_delivery_date,
    DATEDIFF(actual_delivery_date, promised_delivery_date) AS delay_days
FROM purchase_orders;



USE supply_chain_analytics;



SELECT 'suppliers' AS table_name, COUNT(*) AS row_count
FROM suppliers

UNION ALL

SELECT 'purchase_orders', COUNT(*)
FROM purchase_orders

UNION ALL

SELECT 'logistics', COUNT(*)
FROM logistics

UNION ALL

SELECT 'inventory', COUNT(*)
FROM inventory

UNION ALL

SELECT 'production', COUNT(*)
FROM production

UNION ALL

SELECT 'sales_forecast', COUNT(*)
FROM sales_forecast

UNION ALL

SELECT 'calendar', COUNT(*)
FROM calendar;


USE supply_chain_analytics;

SELECT
    purchase_order_id,
    supplier_id,
    promised_delivery_date,
    actual_delivery_date,
    DATEDIFF(
        actual_delivery_date,
        promised_delivery_date
    ) AS delay_days
FROM purchase_orders;

SELECT
    s.supplier_name,
    AVG(
        DATEDIFF(
            po.actual_delivery_date,
            po.promised_delivery_date
        )
    ) AS avg_delay_days
FROM purchase_orders po
INNER JOIN suppliers s
    ON po.supplier_id = s.supplier_id
GROUP BY s.supplier_name
ORDER BY avg_delay_days DESC
LIMIT 1;


SELECT
    po.purchase_order_id,
    s.supplier_name,
    po.promised_delivery_date,
    po.actual_delivery_date,
    DATEDIFF(
        po.actual_delivery_date,
        po.promised_delivery_date
    ) AS delay_days
FROM purchase_orders po
INNER JOIN suppliers s
    ON po.supplier_id = s.supplier_id;

SELECT
    s.supplier_name,
    AVG(
        DATEDIFF(
            po.actual_delivery_date,
            po.promised_delivery_date
        )
    ) AS avg_delay_days
FROM purchase_orders po
INNER JOIN suppliers s
    ON po.supplier_id = s.supplier_id
GROUP BY s.supplier_name
ORDER BY avg_delay_days DESC;

SELECT
    s.supplier_name,
    COUNT(*) AS total_orders,
    SUM(
        CASE
            WHEN po.actual_delivery_date >
                 po.promised_delivery_date
            THEN 1
            ELSE 0
        END
    ) AS late_deliveries
FROM purchase_orders po
INNER JOIN suppliers s
    ON po.supplier_id = s.supplier_id
GROUP BY s.supplier_name;

use supply_chain_analytics;

SELECT
    s.supplier_name,
    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN po.actual_delivery_date <=
                 po.promised_delivery_date
            THEN 1
            ELSE 0
        END
    ) AS on_time_orders,

    ROUND(
        (
            SUM(
                CASE
                    WHEN po.actual_delivery_date <=
                         po.promised_delivery_date
                    THEN 1
                    ELSE 0
                END
            ) * 100.0
        ) / COUNT(*),
        2
    ) AS on_time_delivery_percentage

FROM purchase_orders po
INNER JOIN suppliers s
    ON po.supplier_id = s.supplier_id

GROUP BY s.supplier_name

ORDER BY on_time_delivery_percentage DESC;


