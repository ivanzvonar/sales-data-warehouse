# Star Schema Documentation

## Overview

The warehouse uses a **star schema** — the most common data warehouse modeling pattern. It consists of one central fact table (`fact_sales`) connected to four dimension tables.

---

## Why Star Schema?

| Advantage | Explanation |
|---|---|
| Simple joins | Fact table connects directly to each dimension — no complex multi-level joins |
| Query performance | Fewer joins = faster analytical queries |
| BI tool compatibility | Tableau, Power BI, and similar tools work naturally with star schemas |
| Readability | Easy to understand and extend |

**Trade-off:** Some data redundancy in dimension tables, but this is acceptable for analytical workloads.

---

## Tables

### fact_sales (Fact Table)

The central table. Each row represents one sale event.

| Column | Type | Description |
|---|---|---|
| id | INT (PK) | Auto-increment primary key |
| date_id | INT (FK) | Reference to dim_date |
| item_id | INT (FK) | Reference to dim_item |
| supplier_id | INT (FK) | Reference to dim_supplier |
| retail_sales | FLOAT | Retail sales quantity |
| retail_transfers | FLOAT | Stock transfer value between locations |
| warehouse_sales | FLOAT | Direct warehouse sales value |

---

### dim_date

| Column | Type | Description |
|---|---|---|
| id | INT (PK) | Auto-increment primary key |
| month | INT | Month number (1–12) |
| year | INT | Year (e.g., 2020) |

Available periods in dataset: months 1, 3, 7, 9 of 2020.

---

### dim_item

| Column | Type | Description |
|---|---|---|
| id | INT (PK) | Auto-increment primary key |
| item_code | VARCHAR(100) | Unique product code |
| item_description | VARCHAR(1000) | Full product name |
| item_type_id | INT (FK) | Reference to dim_item_type |

---

### dim_item_type

| Column | Type | Description |
|---|---|---|
| id | INT (PK) | Auto-increment primary key |
| item_type | VARCHAR(1000) | Product category (e.g., WINE, BEER, LIQUOR) |

---

### dim_supplier

| Column | Type | Description |
|---|---|---|
| id | INT (PK) | Auto-increment primary key |
| supplier_name | VARCHAR(255) | Supplier company name |

---

## Entity Relationship Diagram

```
dim_item_type
┌─────────────────────┐
│ id (PK)             │
│ item_type           │
└──────────┬──────────┘
           │ (1:N)
           │
dim_item   │
┌─────────────────────┐
│ id (PK)             │
│ item_code           │
│ item_description    │
│ item_type_id (FK) ──┘
└──────────┬──────────┘
           │ (1:N)
           │
           ├──────────────── fact_sales ─────────────────┐
           │                ┌────────────────────────┐    │
           │                │ id (PK)                │    │
           └────────────────┤ item_id (FK)           │    │
                            │ date_id (FK)           ├────┤
                            │ supplier_id (FK)       │    │
                            │ retail_sales           │    │
                            │ retail_transfers       │    │
                            │ warehouse_sales        │    │
                            └────────────────────────┘    │
                                                          │
                    dim_date          dim_supplier         │
                    ┌──────────┐      ┌──────────────────┐ │
                    │ id (PK)  │      │ id (PK)          │ │
                    │ month    ├──────┤ supplier_name    ├─┘
                    │ year     │      └──────────────────┘
                    └──────────┘
```

---

## Data Flow

```
CSV File (raw data)
       │
       ▼
raw_sales (staging table)
       │
       ├──► dim_date        (DISTINCT month + year)
       ├──► dim_item_type   (DISTINCT item_type)
       ├──► dim_supplier    (DISTINCT supplier)
       ├──► dim_item        (DISTINCT item_code + description + type_id)
       │
       ▼
fact_sales (JOIN all dimensions → insert measures)
       │
       ▼
Tableau (connect via SQL Server → build reports)
```
