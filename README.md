# Sales Data Warehouse and Analytics System

A data warehouse built on a retail sales dataset using a star schema model, with analytics and interactive reports created in Tableau.

---

## Overview

The project covers the full data warehouse pipeline — from raw CSV data, through a star schema in Microsoft SQL Server, to interactive visual reports in Tableau. The domain focuses on retail sales, warehouse sales, and product transfers across different suppliers, product types, and time periods.

---

## Project Structure

```
sales-data-warehouse/
│
├── sql/
│   ├── 01_create_raw_table.sql       # Raw staging table
│   ├── 02_create_dimensions.sql      # Dimension tables (dim_date, dim_item, dim_item_type, dim_supplier)
│   ├── 03_create_fact_table.sql      # Fact table (fact_sales)
│   └── 04_insert_data.sql            # Data population queries
│
├── docs/
│   └── star_schema.md                # Star schema documentation
│
└── README.md
```

---

## Dataset

**Source:** [Retail Sales Data with Seasonal Trends & Marketing](https://www.kaggle.com/datasets/abdullah0a/retail-sales-data-with-seasonal-trends-and-marketing) — Kaggle

| Property | Details |
|---|---|
| Records | 15,732 unique entries |
| Format | CSV |
| Attributes | 9 |
| Year covered | 2020 |

**Attributes in the raw dataset:**

| Column | Description |
|---|---|
| YEAR | Year of sale (2020) |
| MONTH | Month of sale |
| SUPPLIER | Supplier name |
| ITEM_CODE | Product code |
| ITEM_DESCRIPTION | Product description |
| ITEM_TYPE | Product category |
| RETAIL_SALES | Quantity sold at retail |
| RETAIL_TRANSFERS | Value of stock transfers between locations |
| WAREHOUSE_SALES | Value of direct warehouse sales |

---

## Technology Stack

| Tool | Purpose |
|---|---|
| Microsoft SQL Server Express | Database engine |
| SQL Server Management Studio (SSMS) | Database management and query execution |
| Tableau | Data visualization and interactive reports |

---

## Star Schema

The warehouse is modeled using a **star schema** — one central fact table surrounded by four dimension tables.

```
                    dim_item_type
                    ┌──────────────┐
                    │ id (PK)      │
                    │ item_type    │
                    └──────┬───────┘
                           │
dim_item                   │
┌──────────────────┐        │
│ id (PK)          │        │
│ item_code        ├────────┤
│ item_description │   fact_sales              dim_date
│ item_type_id (FK)│   ┌─────────────────┐    ┌──────────────┐
└──────────────────┘   │ id (PK)         │    │ id (PK)      │
                       │ date_id (FK)    ├────┤ month        │
                       │ item_id (FK)    │    │ year         │
                       │ supplier_id (FK)│    └──────────────┘
                       │ retail_sales    │
                       │ retail_transfers│    dim_supplier
                       │ warehouse_sales ├────┌──────────────────┐
                       └─────────────────┘    │ id (PK)          │
                                              │ supplier_name    │
                                              └──────────────────┘
```

**Why star schema?**
- Simple joins between fact and dimension tables
- Fast analytical queries (filtering, grouping by dimension)
- Well-suited for BI tools like Tableau

---

## SQL — Key Queries

### Raw staging table

```sql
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
```

### Load CSV data

```sql
BULK INSERT raw_sales
FROM 'C:\path\to\Retail and wherehouse Sale.csv'
WITH (
    FORMAT        = 'CSV',
    FIRSTROW      = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR   = '\n',
    TABLOCK
);
```

### Dimension table — dim_date

```sql
CREATE TABLE dim_date (
    id    INT IDENTITY(1,1) PRIMARY KEY,
    month INT NOT NULL,
    year  INT NOT NULL
);
```

### Dimension table — dim_item_type

```sql
CREATE TABLE dim_item_type (
    id        INT IDENTITY(1,1) PRIMARY KEY,
    item_type VARCHAR(1000) NOT NULL
);
```

### Dimension table — dim_supplier

```sql
CREATE TABLE dim_supplier (
    id            INT IDENTITY(1,1) PRIMARY KEY,
    supplier_name VARCHAR(255) NOT NULL
);
```

### Dimension table — dim_item

```sql
CREATE TABLE dim_item (
    id               INT IDENTITY(1,1) PRIMARY KEY,
    item_code        VARCHAR(100)  NOT NULL,
    item_description VARCHAR(1000) NOT NULL,
    item_type_id     INT NOT NULL FOREIGN KEY REFERENCES dim_item_type(id)
);
```

### Fact table — fact_sales

```sql
CREATE TABLE fact_sales (
    id               INT IDENTITY(1,1) PRIMARY KEY,
    date_id          INT NOT NULL FOREIGN KEY REFERENCES dim_date(id),
    item_id          INT NOT NULL FOREIGN KEY REFERENCES dim_item(id),
    supplier_id      INT NOT NULL FOREIGN KEY REFERENCES dim_supplier(id),
    retail_sales     FLOAT,
    retail_transfers FLOAT,
    warehouse_sales  FLOAT
);
```

### Populate dim_date

```sql
INSERT INTO dim_date (month, year)
SELECT DISTINCT [MONTH], [YEAR]
FROM raw_sales
ORDER BY [MONTH];
```

### Populate fact_sales

```sql
INSERT INTO fact_sales (
    date_id, item_id, supplier_id,
    retail_sales, retail_transfers, warehouse_sales
)
SELECT
    d.id AS date_id,
    i.id AS item_id,
    s.id AS supplier_id,
    TRY_CAST(r.RETAIL_SALES    AS FLOAT),
    TRY_CAST(r.RETAIL_TRANSFERS AS FLOAT),
    TRY_CAST(r.WAREHOUSE_SALES  AS FLOAT)
FROM raw_sales r
JOIN dim_date     d ON r.YEAR  = d.year  AND r.MONTH = d.month
JOIN dim_item     i ON r.ITEM_CODE = i.item_code
                   AND r.ITEM_DESCRIPTION = i.item_description
JOIN dim_supplier s ON r.SUPPLIER = s.supplier_name
WHERE
    r.ITEM_CODE        IS NOT NULL AND
    r.ITEM_DESCRIPTION IS NOT NULL AND
    r.SUPPLIER         IS NOT NULL AND
    r.YEAR             IS NOT NULL AND
    r.MONTH            IS NOT NULL;
```

---

## Tableau Reports

Four reports were built in Tableau, connected directly to the SQL Server data warehouse.

### Line Chart — Average Monthly Retail Sales

Displays average retail sales per month across the available months (January, March, July, September 2020). Shows a clear seasonal trend: stable at the start of the year, peak in mid-year (July), declining toward year end.

### Bar Chart — Sales Comparison by Month

Compares four sales measures (Retail Sales, Retail Transfers, Warehouse Sales, Total Sales) grouped by month. July shows the highest values across all categories.

### Horizontal Bar Chart — Top Products by Retail Sales

Ranks products by total retail sales. Top performers:
1. Corona Extra Loose
2. Tito's Handmade Vodka
3. Heineken Loose

### Treemap — Supplier Sales Share

Visualizes each supplier as a rectangle sized by their total sales contribution. Crown Imports holds the largest share.

---

## Setup

### Prerequisites

- [SQL Server Express](https://www.microsoft.com/en-us/sql-server/sql-server-downloads)
- [SQL Server Management Studio (SSMS)](https://learn.microsoft.com/en-us/sql/ssms/download-sql-server-management-studio-ssms)
- [Tableau Desktop](https://www.tableau.com/products/desktop) (or Tableau Public)
- Dataset: download from [Kaggle](https://www.kaggle.com/datasets/abdullah0a/retail-sales-data-with-seasonal-trends-and-marketing)

### Steps

1. Open SSMS and connect to your local SQL Server Express instance using Windows Authentication
2. Create a new database (e.g., `SPPI`)
3. Run the SQL scripts in order: `01` → `02` → `03` → `04`
4. Update the file path in `01_create_raw_table.sql` to match your local CSV location
5. Open Tableau, connect to Microsoft SQL Server, select the `SPPI` database
6. Drag `fact_sales` into the canvas, then add dimension tables via drag and drop

---

## Key Findings

- Sales peak in **July**, consistent with increased demand for beverages in summer months
- **Crown Imports** is the top supplier by total sales volume
- **Corona Extra Loose** is the best-selling individual product
- Warehouse sales and retail transfers follow the same seasonal pattern as retail sales
