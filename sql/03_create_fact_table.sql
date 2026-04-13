-- ============================================================
-- 03_create_fact_table.sql
-- Creates the central fact table for the star schema
-- ============================================================

CREATE TABLE fact_sales (
    id               INT IDENTITY(1,1) PRIMARY KEY,
    date_id          INT NOT NULL FOREIGN KEY REFERENCES dim_date(id),
    item_id          INT NOT NULL FOREIGN KEY REFERENCES dim_item(id),
    supplier_id      INT NOT NULL FOREIGN KEY REFERENCES dim_supplier(id),
    retail_sales     FLOAT,
    retail_transfers FLOAT,
    warehouse_sales  FLOAT
);
