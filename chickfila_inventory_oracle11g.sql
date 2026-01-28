SET DEFINE OFF;

-- =========================
-- Chick-fil-A Inventory DB
-- Oracle 11g (SQL*Plus)
-- =========================

-- ---------- Cleanup (safe to run even if objects don't exist) ----------
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE products';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE categories';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP SEQUENCE categories_seq';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -2289 THEN RAISE; END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'DROP TRIGGER categories_bi';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -4080 THEN RAISE; END IF;
END;
/

-- ---------- Tables ----------
CREATE TABLE categories (
  category_id NUMBER PRIMARY KEY,
  category_name VARCHAR2(50) NOT NULL UNIQUE
);

CREATE TABLE products (
  product_id VARCHAR2(10) PRIMARY KEY,
  product_name VARCHAR2(120) NOT NULL,
  cost NUMBER(6,2) NOT NULL CHECK (cost >= 0),
  serving_inventory NUMBER NOT NULL CHECK (serving_inventory >= 0),
  category_id NUMBER NOT NULL,
  CONSTRAINT fk_products_category
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- ---------- Sequence + Trigger (Oracle 11g style auto-ID) ----------
CREATE SEQUENCE categories_seq
START WITH 1
INCREMENT BY 1;

CREATE OR REPLACE TRIGGER categories_bi
BEFORE INSERT ON categories
FOR EACH ROW
BEGIN
  :NEW.category_id := categories_seq.NEXTVAL;
END;
/

-- ---------- Data: Categories ----------
INSERT INTO categories (category_name) VALUES ('Breakfast');
INSERT INTO categories (category_name) VALUES ('Entrée');
INSERT INTO categories (category_name) VALUES ('Side');

-- ---------- Data: Products ----------
-- Category IDs: 1 Breakfast, 2 Entrée, 3 Side
INSERT INTO products VALUES ('1CFAB','Chick-n-Minis',2.99,245,1);
INSERT INTO products VALUES ('2CFAS','Waffle Potato Fries',1.85,893,3);
INSERT INTO products VALUES ('3CFAE','Chicken Sandwich',3.05,743,2);
INSERT INTO products VALUES ('4CFAB','Bacon, Egg and Cheese Biscuit',2.59,345,1);
INSERT INTO products VALUES ('5CFAE','Deluxe Sandwich',3.65,235,2);
INSERT INTO products VALUES ('6CFAB','Spicy Chicken Biscuit',2.35,290,1);
INSERT INTO products VALUES ('7CFAS','Fruit Cup',4.25,124,3);
INSERT INTO products VALUES ('8CFAE','Spicy Chicken Sandwich',3.89,264,2);
INSERT INTO products VALUES ('9CFAB','Chicken, Egg and Cheese Biscuit',2.59,457,1);
INSERT INTO products VALUES ('10CFAE','Spicy Deluxe Sandwich',3.89,247,2);
INSERT INTO products VALUES ('11CFAS','Side Salad',2.89,233,3);
INSERT INTO products VALUES ('12CFAE','Grilled Chicken Sandwich',4.39,123,2);
INSERT INTO products VALUES ('13CFAB','Chicken Biscuit',2.19,435,1);
INSERT INTO products VALUES ('14CFAS','Mac & Cheese',2.99,432,3);
INSERT INTO products VALUES ('15CFAE','Grilled Chicken Club Sandwich',5.59,235,2);
INSERT INTO products VALUES ('16CFAS','Kale Crunch Side',1.99,60,3);
INSERT INTO products VALUES ('17CFAB','Hash Brown Scramble Burrito',2.55,235,1);
INSERT INTO products VALUES ('18CFAE','Nuggets',3.05,345,2);
INSERT INTO products VALUES ('19CFAS','Greek Yogurt Parfait',2.45,43,3);
INSERT INTO products VALUES ('20CFAE','Grilled Nuggets',3.85,1177,2);
INSERT INTO products VALUES ('21CFAS','Buddy Fruit''s Applesauce',1.59,59,3);
INSERT INTO products VALUES ('22CFAB','Egg White Grill',2.79,1123,1);
INSERT INTO products VALUES ('23CFAE','Chick-n-Strips',3.59,458,2);
INSERT INTO products VALUES ('24CFAB','Hash Brown Scramble Bowl',4.59,39,1);
INSERT INTO products VALUES ('25CFAE','Cool Wrap',5.19,456,2);
INSERT INTO products VALUES ('26CFAB','Sausage, Egg and Cheese Biscuit',2.59,323,1);

COMMIT;

-- ---------- Sanity checks ----------
SELECT COUNT(*) AS products_loaded FROM products;
SELECT COUNT(*) AS categories_loaded FROM categories;

-- ---------- Portfolio Queries ----------
-- 1) Inventory by category (totals + value)
SELECT
  c.category_name,
  COUNT(*) AS item_count,
  SUM(p.serving_inventory) AS total_servings,
  ROUND(SUM(p.cost * p.serving_inventory),2) AS inventory_value
FROM products p
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_name
ORDER BY c.category_name;

-- 2) Highest inventory value items
SELECT
  p.product_id,
  p.product_name,
  c.category_name,
  p.cost,
  p.serving_inventory,
  ROUND(p.cost * p.serving_inventory,2) AS total_value
FROM products p
JOIN categories c ON p.category_id = c.category_id
ORDER BY total_value DESC;

-- 3) Low stock report
SELECT
  p.product_id,
  p.product_name,
  c.category_name,
  p.serving_inventory
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.serving_inventory < 100
ORDER BY p.serving_inventory;

-- 4) Category price stats
SELECT
  c.category_name,
  ROUND(AVG(p.cost),2) AS avg_price,
  MIN(p.cost) AS lowest_price,
  MAX(p.cost) AS highest_price
FROM products p
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_name
ORDER BY c.category_name;
