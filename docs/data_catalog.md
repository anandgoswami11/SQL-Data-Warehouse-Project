
# Data Catalog – SQL Data Warehouse

## 1. Project Overview

This data catalog documents the structure, purpose, and transformations of the SQL Data Warehouse project.

The project follows a Medallion Architecture consisting of three layers:

- **Bronze Layer:** Stores raw data loaded from source systems.
- **Silver Layer:** Cleans, standardizes, and transforms raw data.
- **Gold Layer:** Contains business-ready views designed for reporting and analytics.

## 2. Data Architecture

| Layer | Purpose | Example |
|---|---|---|
| Bronze | Raw source data | `bronze.crm_prd_info` |
| Silver | Cleaned and standardized data | `silver.crm_prd_info` |
| Gold | Business-ready analytical data | `gold.dim_product` |

## 3. Gold Layer – Data Catalog

### View: `gold.dim_product`

**Description:**  
A product dimension view combining product information from the CRM system with category and maintenance information from the ERP system.

**Source Tables:**
- `silver.crm_prd_info`
- `silver.erp_px_cat_g1v2`

**Join Type:** LEFT JOIN

**Join Condition:** `pn.cat_id = pc.id`

**Filter Condition:** `pn.prd_end_date IS NULL`

### Column-Level Data Dictionary

| Column Name | Source Column | Description |
|---|---|---|
| product_key | ROW_NUMBER() | Generated surrogate key |
| product_id | pn.prd_id | Original product ID |
| product_number | pn.prd_key | Product business key |
| product_name | pn.prd_nm | Name of the product |
| category_id | pn.cat_id | Product category identifier |
| category | pc.cat | Product category |
| subcategory | pc.subcat | Product subcategory |
| cost | pn.prd_cost | Product cost |
| product_line | pn.prd_line | Product line classification |
| start_date | pn.prd_start_date | Product start date |
| maintenance | pc.maintenance | Product maintenance information |

## 4. Source Table Catalog

### Table: `silver.crm_prd_info`

**Description:** Contains cleaned product information from the CRM source.

| Column | Description |
|---|---|
| prd_id | Product identifier |
| cat_id | Product category identifier |
| prd_key | Product business key |
| prd_nm | Product name |
| prd_cost | Product cost |
| prd_line | Product line |
| prd_start_date | Product start date |
| prd_end_date | Product end date |

### Table: `silver.erp_px_cat_g1v2`

**Description:** Contains product category and maintenance information from the ERP source.

| Column | Description |
|---|---|
| id | Category identifier |
| cat | Category name |
| subcat | Subcategory name |
| maintenance | Maintenance information |

## 5. Data Transformation Rules

| Transformation | Business Rule |
|---|---|
| Surrogate Key | Generate product key using ROW_NUMBER() |
| Table Join | Join CRM products with ERP categories |
| Historical Filtering | Exclude products where `prd_end_date` is not NULL |
| Category Mapping | Retrieve category from ERP |
| Subcategory Mapping | Retrieve subcategory from ERP |
| Maintenance Mapping | Retrieve maintenance information from ERP |

## 6. Data Lineage

```text
CRM Source System
       |
       v
bronze.crm_prd_info
       |
       v
silver.crm_prd_info
       |
       |
       +----------------------+
                              |
                              v
                       gold.dim_product
                              ^
                              |
       +----------------------+
       |
       v
silver.erp_px_cat_g1v2
       ^
       |
bronze.erp_px_cat_g1v2
       |
ERP Source System
```

## 7. SQL Query to Access the Gold View

```sql
SELECT *
FROM gold.dim_product;
```

## 8. Project Benefits

- Centralized product information.
- Integration of CRM and ERP data.
- Standardized product dimension.
- Simplified reporting and analysis.
- Ready-to-use data for Power BI dashboards.

---
