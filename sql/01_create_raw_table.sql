-- ============================================================
-- 01_create_raw_table.sql
-- Creates and populates the raw staging table from CSV
-- ============================================================

-- Create staging table
CREATE TABLE raw_sales (
    [YEAR]             INT,
    [MONTH]            INT,
    [SUPPLIER]         VARCHAR(255),
    [ITEM_CODE]        VARCHAR(50),
    [ITEM_DESCRIPTION] VARCHAR(255),
    [ITEM_TYPE]        VARCHAR(50),
    [RETAIL_SALES]     FLOAT,
    [RETAIL_TRANSFERS] FLOAT,
    [WAREHOUSE_SALES]  FLOAT
);

-- Load data from CSV
-- Update the file path to match your local environment
BULK INSERT raw_sales
FROM 'C:\path\to\Retail and wherehouse Sale.csv'
WITH (
    FORMAT          = 'CSV',
    FIRSTROW        = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR   = '\n',
    TABLOCK
);
