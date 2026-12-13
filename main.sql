-- =====================================================
-- Database Lab (PostgreSQL)
-- =====================================================

-- Cleaning the output and execute
DROP VIEW IF EXISTS v_category_lead_summary;
DROP VIEW IF EXISTS v_leads_with_category;
DROP TABLE IF EXISTS leads CASCADE;
DROP TABLE IF EXISTS categories CASCADE;

-- =====================================================
-- 1) CREATE TABLE / PRIMARY KEY / FOREIGN KEY
-- =====================================================
CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);

CREATE TABLE leads (
    lead_id       SERIAL PRIMARY KEY,
    business_name VARCHAR(200) NOT NULL,
    address       VARCHAR(300),
    phone         VARCHAR(30),
    website       VARCHAR(200),
    latitude      NUMERIC(9,6),
    longitude     NUMERIC(9,6),
    category_id   INT,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories (category_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- =====================================================
-- 2) ALTER TABLE
-- =====================================================
-- Adding columns
ALTER TABLE leads ADD COLUMN notes VARCHAR(200);

-- Changing columns
ALTER TABLE leads ALTER COLUMN phone TYPE VARCHAR(40);

-- Adding constraint
ALTER TABLE leads ADD CONSTRAINT uq_leads_phone UNIQUE (phone);

-- Drop columns
ALTER TABLE leads DROP COLUMN notes;

-- =====================================================
-- 3) DROP TABLE
-- =====================================================
CREATE TABLE demo_table (id INT PRIMARY KEY);
DROP TABLE demo_table;

-- =====================================================
-- 4) INSERT
-- =====================================================
INSERT INTO categories (category_name) VALUES
('Restaurant'),       -- 1
('Beauty Salon'),     -- 2
('Oil Change'),       -- 3
('Cafe'),             -- 4
('Pharmacy'),         -- 5
('Auto Repair'),      -- 6
('Gym & Fitness'),    -- 7
('Bookstore'),        -- 8
('Bakery'),           -- 9
('Dental Clinic');    -- 10

INSERT INTO leads (business_name, address, phone, website, latitude, longitude, category_id)
VALUES
('Sabz Restaurant',   'Valiasr St, Tehran',      '021-1111', 'sabz.example.com',    35.721900, 51.409000, 1),
('Nan Restaurant',    'Vanak Sq, Tehran',        '021-2222', 'nan.example.com',     35.757000, 51.410000, 1),
('Kabab House',       'Tajrish, Tehran',         '021-3333', NULL,                  35.804000, 51.433000, 1),
('X Beauty Salon',    'Saadat Abad, Tehran',     '021-4444', 'xbeauty.example.com', 35.787000, 51.368000, 2),
('Rose Salon',        'Shahrak Gharb, Tehran',   '021-5555', NULL,                  35.750000, 51.360000, 2),
('Fast Oil',          'Azadi St, Tehran',        '021-6666', 'fastoil.example.com', 35.700000, 51.330000, 3),
('Quick Lube',        'Karaj Rd, Tehran',        '021-7777', NULL,                  35.720000, 51.280000, 3),
('Golden Cafe',       'Enghelab St, Tehran',     '021-8888', 'golden.example.com',  35.701000, 51.390000, 4),
('Mehr Pharmacy',     'Jordaan Blvd, Tehran',    '021-1010', 'mehrpharma.example.com', 35.762500, 51.418200, 5),
('Pars Auto Service', 'Resalat Hwy, Tehran',     '021-1011', NULL,                  35.741200, 51.452100, 6),
('Aria Gym',          'Pasdaran St, Tehran',     '021-1012', 'ariagym.example.com', 35.774000, 51.465000, 7),
('Ketab Sara',        'Karimkhan St, Tehran',    '021-1013', 'ketabsara.example.com', 35.715500, 51.415000, 8),
('Shirin Bakery',     'Ferdowsi Sq, Tehran',     '021-1014', NULL,                  35.694000, 51.414500, 9),
('Noor Dental',       'Mirdamad Blvd, Tehran',   '021-1015', 'noordental.example.com', 35.761000, 51.432000, 10);

-- =====================================================
-- 4.1) INDEXES
-- =====================================================
CREATE INDEX idx_leads_category_id   ON leads (category_id);
CREATE INDEX idx_leads_business_name ON leads (business_name);
CREATE INDEX idx_leads_lat_lng       ON leads (latitude, longitude);
CREATE INDEX idx_categories_name     ON categories (category_name);

-- =====================================================
-- 4.2) VIEWS
-- =====================================================
CREATE VIEW v_leads_with_category AS
SELECT
    l.lead_id,
    l.business_name,
    COALESCE(c.category_name, 'Uncategorized') AS category_name,
    l.address,
    l.phone,
    l.website,
    l.latitude,
    l.longitude,
    l.created_at
FROM leads l
LEFT JOIN categories c ON l.category_id = c.category_id;

CREATE VIEW v_category_lead_summary AS
SELECT
    c.category_id,
    c.category_name,
    COUNT(l.lead_id)                    AS total_leads,
    COUNT(l.phone)                      AS leads_with_phone,
    COUNT(l.website)                    AS leads_with_website
FROM categories c
LEFT JOIN leads l ON c.category_id = l.category_id
GROUP BY c.category_id, c.category_name
ORDER BY c.category_id;

-- Test Views
SELECT * FROM v_leads_with_category;
SELECT * FROM v_category_lead_summary;

-- =====================================================
-- 5) SELECT / WHERE / ORDER BY / BETWEEN / IN
-- =====================================================
SELECT * FROM leads;

SELECT business_name, phone FROM leads WHERE category_id = 1;

SELECT business_name, latitude FROM leads ORDER BY latitude DESC;

SELECT business_name, latitude FROM leads WHERE latitude BETWEEN 35.70 AND 35.76;

SELECT business_name, category_id FROM leads WHERE category_id IN (1, 2);

-- =====================================================
-- 6) JOIN
-- =====================================================
-- l and c are alias
SELECT l.business_name, c.category_name
FROM leads l
JOIN categories c ON l.category_id = c.category_id;

-- =====================================================
-- 7) COUNT / AVG / MIN / MAX / SUM
-- =====================================================
SELECT COUNT(*)        AS total_leads FROM leads;
SELECT AVG(latitude)   AS avg_lat     FROM leads;
SELECT MIN(latitude)   AS min_lat     FROM leads;
SELECT MAX(latitude)   AS max_lat     FROM leads;
SELECT SUM(latitude)   AS sum_lat     FROM leads;

-- =====================================================
-- 8) GROUP BY / HAVING
-- =====================================================
SELECT c.category_name, COUNT(*) AS lead_count
FROM leads l
JOIN categories c ON l.category_id = c.category_id
GROUP BY c.category_name;

SELECT c.category_name, COUNT(*) AS lead_count
FROM leads l
JOIN categories c ON l.category_id = c.category_id
GROUP BY c.category_name
HAVING COUNT(*) >= 2;

-- =====================================================
-- 9) Select / ALL / ANY
-- =====================================================
SELECT business_name
FROM leads
WHERE category_id IN (SELECT category_id FROM categories WHERE category_name = 'Restaurant');

-- 9.1
SELECT business_name, latitude
FROM leads
WHERE latitude > ALL (SELECT latitude FROM leads WHERE category_id = 3);

-- 9.2
SELECT business_name, latitude
FROM leads
WHERE latitude > ANY (SELECT latitude FROM leads WHERE category_id = 2);

-- =====================================================
-- 10) DECLARE / SET
-- =====================================================
DO $$
DECLARE
    v_total INT;
    v_name  VARCHAR(100);
BEGIN
    v_name := 'Sabz Restaurant';                      -- SET
    SELECT COUNT(*) INTO v_total FROM leads;          -- SELECT
    RAISE NOTICE 'Name: %, Total leads: %', v_name, v_total;
END $$;

-- =====================================================
-- 11) WITH & CTE
-- =====================================================
WITH category_stats AS (
    SELECT category_id, COUNT(*) AS lead_count
    FROM leads
    GROUP BY category_id
)
SELECT * FROM category_stats;

-- =====================================================
-- 12) GETDATE / DATEADD / DATEDIFF / DATEPART
-- =====================================================
-- GETDATE
SELECT CURRENT_TIMESTAMP;

-- DATEADD
SELECT CURRENT_TIMESTAMP + INTERVAL '2 months';

UPDATE leads
SET created_at = created_at - INTERVAL '10 days'
WHERE lead_id IN (1, 2);

-- DATEDIFF
SELECT business_name, CURRENT_DATE - created_at::date AS days_ago
FROM leads;

SELECT business_name
FROM leads
WHERE CURRENT_DATE - created_at::date >= 10;

-- DATEPART
SELECT business_name,
       EXTRACT(YEAR  FROM created_at) AS y,
       EXTRACT(MONTH FROM created_at) AS m,
       EXTRACT(DAY   FROM created_at) AS d
FROM leads;

-- =====================================================
-- 13) SELECT INTO
-- =====================================================
SELECT lead_id, business_name
INTO TEMP TABLE tmp_restaurants
FROM leads
WHERE category_id = 1;

SELECT * FROM tmp_restaurants;

-- 13.1
SELECT lead_id, business_name
INTO TEMP TABLE tmp_structure_only
FROM leads
WHERE 1 = 0;

DROP TABLE tmp_restaurants;
DROP TABLE tmp_structure_only;

-- =====================================================
-- 14) CREATE PROCEDURE / CALL / ALTER
-- =====================================================
CREATE PROCEDURE sp_add_lead (p_name VARCHAR, p_phone VARCHAR, p_category_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO leads (business_name, phone, category_id)
    VALUES (p_name, p_phone, p_category_id);
END;
$$;

-- EXEC
-- CALL sp_add_lead('Test Cafe', '021-9999', 1);

-- ALTER PROCEDURE
CREATE OR REPLACE PROCEDURE sp_add_lead (p_name VARCHAR, p_phone VARCHAR, p_category_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO leads (business_name, phone, category_id)
    VALUES (TRIM(p_name), p_phone, p_category_id);
END;
$$;

-- CALL sp_add_lead('  Test Cafe 2  ', '021-9998', 1);

-- INOUT
CREATE PROCEDURE sp_count_leads (INOUT p_total INT)
LANGUAGE plpgsql
AS $$
BEGIN
    SELECT COUNT(*) INTO p_total FROM leads;
END;
$$;

CALL sp_count_leads(0);

-- =====================================================
-- 15) CREATE FUNCTION / RETURN
-- =====================================================
CREATE FUNCTION fn_lead_label (p_name VARCHAR, p_phone VARCHAR)
RETURNS VARCHAR
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN p_name || ' - ' || COALESCE(p_phone, 'N/A');
END;
$$;

SELECT fn_lead_label(business_name, phone) AS label FROM leads;

-- =====================================================
-- 16) (Inline TVF): RETURNS TABLE
-- =====================================================
CREATE FUNCTION fn_get_leads_by_category (p_category_id INT)
RETURNS TABLE (lead_id INT, business_name VARCHAR, phone VARCHAR)
LANGUAGE sql
AS $$
    SELECT l.lead_id, l.business_name, l.phone
    FROM leads l
    WHERE l.category_id = p_category_id;
$$;

SELECT * FROM fn_get_leads_by_category(1);

-- =====================================================
-- 17) DECLARE @Emp TABLE
-- =====================================================
CREATE FUNCTION fn_get_mul_leads ()
RETURNS TABLE (out_id INT, out_name VARCHAR, out_latitude NUMERIC)
LANGUAGE plpgsql
AS $$
BEGIN
    DROP TABLE IF EXISTS tmp_emp;
    CREATE TEMP TABLE tmp_emp (
        lead_id       INT,
        business_name VARCHAR(200),
        latitude      NUMERIC
    );

    INSERT INTO tmp_emp
    SELECT l.lead_id, l.business_name, l.latitude
    FROM leads l;

    -- 17.1
    UPDATE tmp_emp SET latitude = 36.0 WHERE lead_id = 1;

    RETURN QUERY
    SELECT e.lead_id, e.business_name, e.latitude FROM tmp_emp e;

    DROP TABLE tmp_emp;
END;
$$;

SELECT * FROM fn_get_mul_leads();

SELECT e.out_name, e.out_latitude
FROM fn_get_mul_leads() e
WHERE e.out_latitude > 35.75;

-- =====================================================
-- 18) UPDATE
-- =====================================================
UPDATE leads
SET website = 'kabab.example.com'
WHERE business_name = 'Kabab House';

UPDATE leads
SET latitude = latitude + 0.0001
WHERE category_id = 3;

-- =====================================================
-- 19) DELETE
-- =====================================================
DELETE FROM leads WHERE business_name LIKE 'Test Cafe%';

DELETE FROM leads
WHERE category_id IN (SELECT category_id FROM categories WHERE category_name = 'Oil Change');

SELECT * FROM leads;
