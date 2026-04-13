-- ============================================================
-- 02_create_dimensions.sql
-- Creates all four dimension tables for the star schema
-- ============================================================

-- dim_date: time dimension (month + year)
CREATE TABLE dim_date (
    id    INT IDENTITY(1,1) PRIMARY KEY,
    month INT NOT NULL,
    year  INT NOT NULL
);

-- dim_item_type: product category dimension
CREATE TABLE dim_item_type (
    id        INT IDENTITY(1,1) PRIMARY KEY,
    item_type VARCHAR(1000) NOT NULL
);

-- dim_supplier: supplier dimension
CREATE TABLE dim_supplier (
    id            INT IDENTITY(1,1) PRIMARY KEY,
    supplier_name VARCHAR(255) NOT NULL
);

-- dim_item: product dimension (references dim_item_type)
CREATE TABLE dim_item (
    id               INT IDENTITY(1,1) PRIMARY KEY,
    item_code        VARCHAR(100)  NOT NULL,
    item_description VARCHAR(1000) NOT NULL,
    item_type_id     INT NOT NULL FOREIGN KEY REFERENCES dim_item_type(id)
);
