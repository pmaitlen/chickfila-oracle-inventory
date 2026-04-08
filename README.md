# Chick-fil-A Inventory Database (Oracle 11g)

This project builds a small inventory database in Oracle 11g using a normalized schema with primary/foreign keys.
Because Oracle 11g does not support IDENTITY columns, categories use a SEQUENCE + TRIGGER for auto-generated IDs.

## What it includes
- `categories` and `products` tables
- PK/FK constraints + basic data validation checks
- Oracle 11g sequence + trigger for category IDs
- Data inserts (26 products)
- Reporting queries:
  - Inventory value by category
  - Highest-value items
  - Low stock report
  - Category price statistics

## How to run (SQL*Plus)

1. Connect:
sqlplus / as sysdba

2. Run:
@chickfila_inventory_oracle11g.sql

Expected result: products_loaded = 26 and categories_loaded = 3.
