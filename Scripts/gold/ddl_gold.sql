
/*
===========================================================
PROJECT     : SQL Data Warehouse
LAYER       : GOLD
PURPOSE     : Create Dimension and Fact Views
AUTHOR      : Anand Goswami

GOLD LAYER OBJECTS:
1. gold.dim_customer
2. gold.dim_product
3. gold.fact_sales
===========================================================
*/

USE DataWarehouse;
GO

/*=========================================================
  1. CUSTOMER DIMENSION
  Description:
  Combines customer information from CRM and ERP sources.
=========================================================*/

CREATE OR ALTER VIEW gold.dim_customer AS

SELECT
    -- Generate unique surrogate key
    ROW_NUMBER() OVER (ORDER BY ci.cst_id) AS customer_key,

    -- Customer details from CRM
    ci.cst_id AS customer_id,
    ci.cst_key AS customer_number,
    ci.cst_firstname AS first_name,
    ci.cst_lastname AS last_name,

    -- Customer location from ERP
    la.cntry AS country,

    -- Customer attributes
    ci.cst_marital_status AS marital_status,

    -- CRM is the master source for gender
    CASE
        WHEN ci.cst_gndr <> 'n/a'
            THEN ci.cst_gndr
        ELSE COALESCE(ca.gen, 'n/a')
    END AS gender,

    ca.bdate AS birth_date,
    ci.cst_create_date AS create_date

FROM silver.crm_cust_info ci

LEFT JOIN silver.erp_cust_AZ12 ca
    ON ci.cst_key = ca.cid

LEFT JOIN silver.erp_loc_A101 la
    ON ci.cst_key = la.cid;
GO

/*
CUSTOMER DIMENSION EXPLANATION:
- ROW_NUMBER() generates a surrogate customer key.
- CRM provides primary customer information.
- ERP provides additional gender and birth date details.
- LEFT JOIN preserves all CRM customer records.
- CASE and COALESCE handle gender information.
*/


/*=========================================================
  2. PRODUCT DIMENSION
  Description:
  Combines product information with category details.
=========================================================*/

CREATE OR ALTER VIEW gold.dim_product AS

SELECT
    -- Generate unique surrogate key
    ROW_NUMBER() OVER (
        ORDER BY pn.prd_start_date, pn.prd_key
    ) AS product_key,

    -- Product information
    pn.prd_id AS product_id,
    pn.prd_key AS product_number,
    pn.prd_nm AS product_name,

    -- Product category information
    pn.cat_id AS category_id,
    pc.cat AS category,
    pc.subcat AS subcategory,

    -- Product attributes
    pn.prd_cost AS cost,
    pn.prd_line AS product_line,
    pn.prd_start_date AS start_date,
    pc.maintenance

FROM silver.crm_prd_info pn

LEFT JOIN silver.erp_px_cat_g1v2 pc
    ON pn.cat_id = pc.id

-- Include only active product records
WHERE pn.prd_end_date IS NULL;
GO

/*
PRODUCT DIMENSION EXPLANATION:
- ROW_NUMBER() generates a surrogate product key.
- CRM provides product information.
- ERP provides category and subcategory details.
- LEFT JOIN combines product and category data.
- WHERE filters currently active product records.
*/


/*=========================================================
  3. SALES FACT
  Description:
  Combines sales transactions with customer and product
  dimensions for business reporting and analytics.
=========================================================*/

CREATE OR ALTER VIEW gold.fact_sales AS

SELECT
    -- Sales transaction information
    sd.sls_ord_num AS order_number,

    -- Dimension keys
    pr.product_key,
    cu.customer_id,

    -- Order dates
    sd.sls_order_dt AS order_date,
    sd.sls_ship_dt AS shipping_date,
    sd.sls_due_dt AS due_date,

    -- Sales measures
    sd.sls_sales AS sales_amount,
    sd.sls_quantity AS sales_quantity,
    sd.sls_price AS price

FROM silver.crm_sales_details sd

-- Connect sales with product dimension
LEFT JOIN gold.dim_product pr
    ON sd.sls_prd_key = pr.product_number

-- Connect sales with customer dimension
LEFT JOIN gold.dim_customer cu
    ON sd.sls_cust_id = cu.customer_id;
GO

/*
SALES FACT EXPLANATION:
- CRM sales details provide transaction records.
- Product Dimension provides product surrogate keys.
- Customer Dimension provides customer information.
- LEFT JOIN preserves sales records even when
  dimension matches are unavailable.
- Sales measures support business reporting.

===========================================================
GOLD LAYER VALIDATION
===========================================================
*/

SELECT * FROM gold.dim_customer;
SELECT * FROM gold.dim_product;
SELECT * FROM gold.fact_sales;

/*
DATA MODEL:
- dim_customer : Customer descriptive information.
- dim_product  : Product descriptive information.
- fact_sales   : Sales transactions and measures.

SQL CONCEPTS:
CREATE OR ALTER VIEW, ROW_NUMBER(), CASE WHEN,
COALESCE(), LEFT JOIN, WHERE, Dimensional Modeling.
===========================================================
*/
