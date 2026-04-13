-- ============================================================
-- 04_insert_data.sql
-- Populates all dimension tables and the fact table
-- from the raw_sales staging table
-- ============================================================

-- Populate dim_date
INSERT INTO dim_date (month, year)
SELECT DISTINCT [MONTH], [YEAR]
FROM raw_sales
ORDER BY [MONTH];

-- Populate dim_item_type
INSERT INTO dim_item_type (item_type)
SELECT DISTINCT [ITEM_TYPE]
FROM raw_sales
WHERE [ITEM_TYPE] IS NOT NULL;

-- Populate dim_supplier
INSERT INTO dim_supplier (supplier_name)
SELECT DISTINCT [SUPPLIER]
FROM raw_sales
WHERE [SUPPLIER] IS NOT NULL;

-- Populate dim_item
INSERT INTO dim_item (item_code, item_description, item_type_id)
SELECT DISTINCT
    r.[ITEM_CODE],
    r.[ITEM_DESCRIPTION],
    t.id AS item_type_id
FROM raw_sales r
JOIN dim_item_type t ON r.[ITEM_TYPE] = t.item_type
WHERE r.[ITEM_CODE]        IS NOT NULL
  AND r.[ITEM_DESCRIPTION] IS NOT NULL;

-- Populate fact_sales
INSERT INTO fact_sales (
    date_id,
    item_id,
    supplier_id,
    retail_sales,
    retail_transfers,
    warehouse_sales
)
SELECT
    d.id AS date_id,
    i.id AS item_id,
    s.id AS supplier_id,
    TRY_CAST(r.[RETAIL_SALES]     AS FLOAT),
    TRY_CAST(r.[RETAIL_TRANSFERS] AS FLOAT),
    TRY_CAST(r.[WAREHOUSE_SALES]  AS FLOAT)
FROM raw_sales r
JOIN dim_date     d ON r.[YEAR]  = d.year  AND r.[MONTH] = d.month
JOIN dim_item     i ON r.[ITEM_CODE]        = i.item_code
                   AND r.[ITEM_DESCRIPTION] = i.item_description
JOIN dim_supplier s ON r.[SUPPLIER]         = s.supplier_name
WHERE
    r.[ITEM_CODE]        IS NOT NULL AND
    r.[ITEM_DESCRIPTION] IS NOT NULL AND
    r.[SUPPLIER]         IS NOT NULL AND
    r.[YEAR]             IS NOT NULL AND
    r.[MONTH]            IS NOT NULL;
