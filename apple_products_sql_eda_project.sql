-- ============================================================
--   APPLE PRODUCTS SALES & PERFORMANCE ANALYSIS
--   Complete SQL + EDA Portfolio Project
--   Dataset  : apple_products_dataset.csv (100,000 rows)
--   Author   : [Dinesh R]
--   Tool     : MySQL / PostgreSQL / SQLite compatible
-- ============================================================

/*
==============================================================
  SECTION 0  –  TABLE CREATION
  Import the CSV into a table before running the queries below.
==============================================================
*/

CREATE TABLE apple_products (
    product_id      VARCHAR(10)   PRIMARY KEY,
    category        VARCHAR(50),
    model_name      VARCHAR(100),
    release_year    INT,
    price           DECIMAL(10,2),
    rating          DECIMAL(3,1),
    color           VARCHAR(50),
    storage         VARCHAR(20),
    ram             VARCHAR(10),
    cpu             VARCHAR(50),
    gpu             VARCHAR(50),
    screen_size     VARCHAR(20),
    battery_mAh     INT,
    weight_grams    INT,
    dimensions_mm   VARCHAR(50),
    warranty        VARCHAR(20),
    country_origin  VARCHAR(50),
    seller_id       VARCHAR(20),
    in_stock        BOOLEAN,
    review_count    INT
);

/* ============================================================
   SECTION 1  –  BUSINESS UNDERSTANDING
   ============================================================
   BUSINESS PROBLEM:
   Apple Inc. needs to understand how its product portfolio
   performs across different categories, markets, and time
   periods. Specifically, management wants answers to:

   1. Which product categories generate the most revenue?
   2. Which markets (countries) are underperforming?
   3. Are newer products rated higher than older ones?
   4. How does pricing differ across specs (storage, RAM, CPU)?
   5. Which sellers carry the most inventory and top products?
   6. How does stock availability affect review volume?

   WHY IT MATTERS:
   - Pricing decisions: Correct overpriced/underpriced products.
   - Inventory management: Avoid stockouts on top-rated items.
   - Market strategy: Focus marketing spend on best markets.
   - Product roadmap: Retire low-rated models, invest in winners.
============================================================ */


/* ============================================================
   SECTION 2  –  DATA UNDERSTANDING
   ============================================================
   COLUMN DESCRIPTIONS:
   - product_id     : Unique identifier (VARCHAR) – Primary Key
   - category       : Product line (iPhone/iPad/iMac/MacBook/
                      AirPods/Apple Watch) – CATEGORICAL
   - model_name     : Model code (e.g. Model-754) – CATEGORICAL
   - release_year   : Year the product was released – NUMERICAL (discrete)
   - price          : Retail price in USD – NUMERICAL (continuous)
   - rating         : Customer rating 1.0–5.0 – NUMERICAL (continuous)
   - color          : Product color variant – CATEGORICAL
   - storage        : Storage capacity (32GB–2TB) – CATEGORICAL (ordinal)
   - ram            : RAM (4GB–32GB) – CATEGORICAL (ordinal)
   - cpu            : Processor chip (A14/A15/A16/M1/M2/M3) – CATEGORICAL
   - gpu            : GPU model – CATEGORICAL
   - screen_size    : Screen diagonal in inches – CATEGORICAL
   - battery_mAh    : Battery capacity in milliamp-hours – NUMERICAL
   - weight_grams   : Product weight – NUMERICAL
   - dimensions_mm  : Physical size string – TEXT (needs parsing)
   - warranty       : Warranty period (6 Months/1 Year/2 Years) – CATEGORICAL (ordinal)
   - country_origin : Country where sold/registered – CATEGORICAL
   - seller_id      : Seller code – CATEGORICAL
   - in_stock       : Boolean stock flag – BOOLEAN
   - review_count   : Number of customer reviews – NUMERICAL (discrete)
============================================================ */


/* ============================================================
   SECTION 3  –  DATA CLEANING
   ============================================================ */

-- ─────────────────────────────────────────────────────────────
-- 3.1  CHECK FOR NULL VALUES IN EVERY COLUMN
-- ─────────────────────────────────────────────────────────────
-- What it does: Counts missing (NULL) values in each column.
-- Why it matters: NULLs in price or rating would break
--   aggregations and give wrong averages.

SELECT
    SUM(CASE WHEN product_id     IS NULL THEN 1 ELSE 0 END) AS null_product_id,
    SUM(CASE WHEN category       IS NULL THEN 1 ELSE 0 END) AS null_category,
    SUM(CASE WHEN model_name     IS NULL THEN 1 ELSE 0 END) AS null_model_name,
    SUM(CASE WHEN release_year   IS NULL THEN 1 ELSE 0 END) AS null_release_year,
    SUM(CASE WHEN price          IS NULL THEN 1 ELSE 0 END) AS null_price,
    SUM(CASE WHEN rating         IS NULL THEN 1 ELSE 0 END) AS null_rating,
    SUM(CASE WHEN color          IS NULL THEN 1 ELSE 0 END) AS null_color,
    SUM(CASE WHEN storage        IS NULL THEN 1 ELSE 0 END) AS null_storage,
    SUM(CASE WHEN ram             IS NULL THEN 1 ELSE 0 END) AS null_ram,
    SUM(CASE WHEN country_origin IS NULL THEN 1 ELSE 0 END) AS null_country,
    SUM(CASE WHEN in_stock       IS NULL THEN 1 ELSE 0 END) AS null_in_stock,
    SUM(CASE WHEN review_count   IS NULL THEN 1 ELSE 0 END) AS null_review_count
FROM apple_products;


-- ─────────────────────────────────────────────────────────────
-- 3.2  CHECK FOR DUPLICATE PRODUCT IDs
-- ─────────────────────────────────────────────────────────────
-- What it does: Finds product_ids that appear more than once.
-- Why it matters: Duplicates inflate revenue/count metrics.

SELECT
    product_id,
    COUNT(*) AS occurrences
FROM apple_products
GROUP BY product_id
HAVING COUNT(*) > 1;
-- Expected result: 0 rows (dataset is clean on this column)


-- ─────────────────────────────────────────────────────────────
-- 3.3  STANDARDISE TEXT COLUMNS (uppercase/trim spacing)
-- ─────────────────────────────────────────────────────────────
-- What it does: Removes accidental leading/trailing spaces and
--   normalises case so 'iphone' and 'iPhone' count as the same.

-- Preview inconsistencies first:
SELECT DISTINCT category FROM apple_products ORDER BY category;
SELECT DISTINCT country_origin FROM apple_products ORDER BY country_origin;

-- Clean them in a staging view:
CREATE OR REPLACE VIEW v_apple_products_clean AS
SELECT
    product_id,
    TRIM(UPPER(category))        AS category,
    TRIM(model_name)             AS model_name,
    release_year,
    price,
    rating,
    TRIM(color)                  AS color,   -- fixed
    TRIM(UPPER(storage))         AS storage,
    TRIM(UPPER(ram))             AS ram,
    TRIM(cpu)                    AS cpu,
    TRIM(gpu)                    AS gpu,
    screen_size,
    battery_mAh,
    weight_grams,
    dimensions_mm,
    TRIM(warranty)               AS warranty,
    TRIM(country_origin)         AS country_origin,  -- fixed
    seller_id,
    in_stock,
    review_count
FROM apple_products;
-- NOTE: Use this view (v_apple_products_clean) for all analyses below.


-- ─────────────────────────────────────────────────────────────
-- 3.4  VALIDATE NUMERICAL RANGES
-- ─────────────────────────────────────────────────────────────
-- What it does: Confirms price and rating stay within sensible
--   business limits. Flags any records that look wrong.

-- Price check (expect $300 – $3500):
SELECT
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    AVG(price) AS avg_price,
    COUNT(*)   AS total_rows
FROM apple_products;

-- Rating check (expect 1.0 – 5.0):
SELECT
    MIN(rating) AS min_rating,
    MAX(rating) AS max_rating
FROM apple_products;

-- Flag records with suspicious price (outside 3 standard deviations):
SELECT product_id, category, price
FROM apple_products
WHERE price > (SELECT AVG(price) + 3 * STDDEV(price) FROM apple_products)
   OR price < (SELECT AVG(price) - 3 * STDDEV(price) FROM apple_products);
-- → Inspect these rows; they may be data errors or premium bundles.


-- ─────────────────────────────────────────────────────────────
-- 3.5  CONVERT WARRANTY TO A SORTABLE NUMBER (months)
-- ─────────────────────────────────────────────────────────────
-- Why: '1 Year' > '6 Months' logically but not alphabetically.
--   Converting to numeric months enables ORDER BY and comparisons.

SELECT
    product_id,
    warranty,
    CASE
        WHEN warranty = '6 Months' THEN 6
        WHEN warranty = '1 Year'   THEN 12
        WHEN warranty = '2 Years'  THEN 24
        ELSE NULL
    END AS warranty_months
FROM apple_products
LIMIT 10;


/* ============================================================
   SECTION 4  –  ADVANCED SQL TECHNIQUES
   ============================================================ */

-- ─────────────────────────────────────────────────────────────
-- 4.1  GROUP BY + AGGREGATION
--      "Revenue summary by product category"
-- ─────────────────────────────────────────────────────────────
-- Business Question: Which product category generates the most
--   total revenue? What is the average price and rating?
-- Insight use: Guides where to invest in R&D and marketing.

SELECT
    category,
    COUNT(*)                         AS total_products,
    ROUND(SUM(price), 2)             AS total_revenue,
    ROUND(AVG(price), 2)             AS avg_price,
    ROUND(AVG(rating), 2)            AS avg_rating,
    SUM(review_count)                AS total_reviews
FROM apple_products
GROUP BY category
ORDER BY total_revenue DESC;


-- ─────────────────────────────────────────────────────────────
-- 4.2  HAVING CLAUSE
--      "Only show high-volume, well-rated categories"
-- ─────────────────────────────────────────────────────────────
-- Business Question: Which categories have a high number of
--   products AND maintain an average rating above 3.5?
-- Insight use: Identifies reliable product lines.

SELECT
    category,
    COUNT(*)              AS total_products,
    ROUND(AVG(rating), 2) AS avg_rating,
    ROUND(AVG(price), 2)  AS avg_price
FROM apple_products
GROUP BY category
HAVING COUNT(*) > 5000
   AND AVG(rating) > 3.5
ORDER BY avg_rating DESC;


-- ─────────────────────────────────────────────────────────────
-- 4.3  SUBQUERY
--      "Products priced above their category average"
-- ─────────────────────────────────────────────────────────────
-- Business Question: Which specific products are priced above
--   their own category's average? (Potential premium segment)
-- Insight use: Identify upsell candidates and pricing outliers.

SELECT
    p.product_id,
    p.category,
    p.model_name,
    p.price,
    ROUND(cat_avg.avg_cat_price, 2) AS category_avg_price,
    ROUND(p.price - cat_avg.avg_cat_price, 2) AS price_premium
FROM apple_products p
JOIN (
    SELECT category, AVG(price) AS avg_cat_price
    FROM apple_products
    GROUP BY category
) AS cat_avg ON p.category = cat_avg.category
WHERE p.price > cat_avg.avg_cat_price
ORDER BY price_premium DESC
LIMIT 20;


-- ─────────────────────────────────────────────────────────────
-- 4.4  CTE (Common Table Expression)
--      "Top 3 products by rating within each category"
-- ─────────────────────────────────────────────────────────────
-- Business Question: For each product category, which are the
--   top-3 rated products?  Great for featured product lists.
-- Insight use: Homepage featuring, email campaigns, app highlights.

WITH ranked_products AS (
    -- Step 1: Rank products within each category by rating (desc)
    SELECT
        product_id,
        category,
        model_name,
        price,
        rating,
        review_count,
        -- DENSE_RANK: no gaps in rank even if two products tie
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY rating DESC, review_count DESC
        ) AS rating_rank
    FROM apple_products
)
-- Step 2: Filter only top 3 per category
SELECT *
FROM ranked_products
WHERE rating_rank <= 3
ORDER BY category, rating_rank;


-- ─────────────────────────────────────────────────────────────
-- 4.5  WINDOW FUNCTIONS – ROW_NUMBER, RANK, DENSE_RANK
--      "Price ranking within each category"
-- ─────────────────────────────────────────────────────────────
-- These three window functions all rank rows, but handle TIES
--   differently:
--   ROW_NUMBER  → always unique (1,2,3,4,5)
--   RANK        → ties share a rank, next rank skips (1,2,2,4)
--   DENSE_RANK  → ties share a rank, no gaps (1,2,2,3)

SELECT
    product_id,
    category,
    price,
    rating,
    ROW_NUMBER()  OVER (PARTITION BY category ORDER BY price DESC)  AS row_num,
    RANK()        OVER (PARTITION BY category ORDER BY price DESC)  AS price_rank,
    DENSE_RANK()  OVER (PARTITION BY category ORDER BY price DESC)  AS dense_rank_data
FROM apple_products
ORDER BY category, price_rank
LIMIT 30;


-- ─────────────────────────────────────────────────────────────
-- 4.6  WINDOW FUNCTION – Running Total Revenue by Year
-- ─────────────────────────────────────────────────────────────
-- Business Question: How is total revenue accumulating year
--   over year? Helps in growth trajectory analysis.

SELECT
    release_year,
    ROUND(SUM(price), 2)  AS yearly_revenue,
    ROUND(
        SUM(SUM(price)) OVER (ORDER BY release_year ROWS UNBOUNDED PRECEDING),
        2
    ) AS running_total_revenue
FROM apple_products
GROUP BY release_year
ORDER BY release_year;


-- ─────────────────────────────────────────────────────────────
-- 4.7  WINDOW FUNCTION – LAG/LEAD for Year-over-Year Growth
-- ─────────────────────────────────────────────────────────────
-- Business Question: Did average price go up or down compared
--   to the previous year?

WITH yearly_avg AS (
    SELECT
        release_year,
        ROUND(AVG(price), 2) AS avg_price
    FROM apple_products
    GROUP BY release_year
)
SELECT
    release_year,
    avg_price,
    LAG(avg_price) OVER (ORDER BY release_year) AS prev_year_avg_price,
    ROUND(
        avg_price - LAG(avg_price) OVER (ORDER BY release_year),
        2
    ) AS yoy_price_change,
    ROUND(
        100.0 * (avg_price - LAG(avg_price) OVER (ORDER BY release_year))
              / LAG(avg_price) OVER (ORDER BY release_year),
        2
    ) AS yoy_pct_change
FROM yearly_avg
ORDER BY release_year;


-- ─────────────────────────────────────────────────────────────
-- 4.8  CASE WHEN for Business Logic Segmentation
--      "Customer / product segmentation"
-- ─────────────────────────────────────────────────────────────
-- Business Question: Classify products into price tiers and
--   rating tiers for targeted promotions.

SELECT
    product_id,
    category,
    price,
    rating,

    -- Price Tier
    CASE
        WHEN price < 700            THEN 'Budget'
        WHEN price BETWEEN 700 AND 1500 THEN 'Mid-Range'
        WHEN price BETWEEN 1501 AND 2500 THEN 'Premium'
        ELSE                             'Ultra-Premium'
    END AS price_tier,

    -- Rating Tier
    CASE
        WHEN rating >= 4.5 THEN 'Excellent'
        WHEN rating >= 3.5 THEN 'Good'
        WHEN rating >= 2.5 THEN 'Average'
        ELSE                    'Poor'
    END AS rating_tier,

    -- Stock Status label
    CASE
        WHEN in_stock = TRUE THEN 'Available'
        ELSE                      'Out of Stock'
    END AS stock_status

FROM apple_products
LIMIT 20;


-- ─────────────────────────────────────────────────────────────
-- 4.9  INNER JOIN – (Simulated self-join)
--      "Match products with the same category and storage"
-- ─────────────────────────────────────────────────────────────
-- In a real database you'd join Orders → Products → Customers.
-- Here we demonstrate a self-join to find competitor models
-- within the same category and storage tier.

SELECT
    a.product_id     AS product_a,
    b.product_id     AS product_b,
    a.category,
    a.storage,
    a.price          AS price_a,
    b.price          AS price_b,
    ROUND(ABS(a.price - b.price), 2) AS price_gap
FROM apple_products a
INNER JOIN apple_products b
    ON  a.category = b.category
    AND a.storage  = b.storage
    AND a.product_id <> b.product_id   -- exclude self-matches
    AND a.product_id < b.product_id    -- avoid duplicating pairs
ORDER BY price_gap DESC
LIMIT 20;


-- ─────────────────────────────────────────────────────────────
-- 4.10  LEFT JOIN – Seller analysis
--       Demonstrate LEFT JOIN with a derived seller summary
-- ─────────────────────────────────────────────────────────────
-- Business Question: For each seller, what is their total
--   product count and their average product rating?
--   A LEFT JOIN ensures sellers with zero matching products
--   still appear (common in real sales dashboards).

WITH seller_summary AS (
    SELECT
        seller_id,
        COUNT(*)              AS total_listed,
        ROUND(AVG(price), 2)  AS avg_price,
        ROUND(AVG(rating), 2) AS avg_rating,
        SUM(review_count)     AS total_reviews,
        SUM(CASE WHEN in_stock = TRUE THEN 1 ELSE 0 END) AS in_stock_count
    FROM apple_products
    GROUP BY seller_id
)
SELECT
    s.seller_id,
    s.total_listed,
    s.avg_price,
    s.avg_rating,
    s.total_reviews,
    s.in_stock_count,
    ROUND(100.0 * s.in_stock_count / s.total_listed, 1) AS stock_pct
FROM seller_summary s
ORDER BY s.total_listed DESC
LIMIT 20;


/* ============================================================
   SECTION 5  –  EXPLORATORY DATA ANALYSIS (EDA)
   ============================================================ */

-- ─────────────────────────────────────────────────────────────
-- 5.1  TREND ANALYSIS – Average price per year per category
-- ─────────────────────────────────────────────────────────────
-- Business Question: Are Apple product prices rising over time?
--   Which category has seen the steepest price increase?

SELECT
    release_year,
    category,
    COUNT(*)              AS product_count,
    ROUND(AVG(price), 2)  AS avg_price,
    ROUND(MIN(price), 2)  AS min_price,
    ROUND(MAX(price), 2)  AS max_price
FROM apple_products
GROUP BY release_year, category
ORDER BY release_year, category;


-- ─────────────────────────────────────────────────────────────
-- 5.2  TOP-PERFORMING CATEGORIES by Revenue, Rating & Reviews
-- ─────────────────────────────────────────────────────────────

SELECT
    category,
    COUNT(*)                             AS num_products,
    ROUND(SUM(price), 2)                 AS total_revenue,
    ROUND(AVG(rating), 2)                AS avg_rating,
    SUM(review_count)                    AS total_reviews,
    ROUND(SUM(review_count) * 1.0
        / COUNT(*), 1)                   AS avg_reviews_per_product
FROM apple_products
GROUP BY category
ORDER BY total_revenue DESC;


-- ─────────────────────────────────────────────────────────────
-- 5.3  COUNTRY-LEVEL MARKET ANALYSIS
-- ─────────────────────────────────────────────────────────────
-- Business Question: Which countries have the highest-rated
--   products? Are premium products concentrated in specific
--   markets?

SELECT
    country_origin,
    COUNT(*)              AS total_products,
    ROUND(AVG(price), 2)  AS avg_price,
    ROUND(AVG(rating), 2) AS avg_rating,
    SUM(review_count)     AS total_reviews,
    SUM(CASE WHEN in_stock = FALSE THEN 1 ELSE 0 END) AS out_of_stock
FROM apple_products
GROUP BY country_origin
ORDER BY avg_rating DESC;


-- ─────────────────────────────────────────────────────────────
-- 5.4  DETECT ANOMALIES – Expensive products with low ratings
-- ─────────────────────────────────────────────────────────────
-- These are "bad value" products – high cost but poor customer
-- satisfaction.  Immediate business attention needed.

SELECT
    product_id,
    category,
    model_name,
    price,
    rating,
    review_count,
    country_origin
FROM apple_products
WHERE price    > 2500       -- high price
  AND rating   < 2.5        -- low rating
  AND review_count > 100    -- enough reviews to be statistically reliable
ORDER BY price DESC, rating ASC
LIMIT 20;


-- ─────────────────────────────────────────────────────────────
-- 5.5  CUSTOMER SEGMENT – Best value products
--      High rating + low price = "value champions"
-- ─────────────────────────────────────────────────────────────

SELECT
    product_id,
    category,
    model_name,
    price,
    rating,
    review_count,
    ROUND(rating / price * 1000, 4) AS value_score  -- higher = better value
FROM apple_products
WHERE rating >= 4.0
ORDER BY value_score DESC
LIMIT 20;


-- ─────────────────────────────────────────────────────────────
-- 5.6  TIME-BASED ANALYSIS – Release year × Rating trend
-- ─────────────────────────────────────────────────────────────
-- Business Question: Are newer products better received by
--   customers?  Does quality improve year-over-year?

SELECT
    release_year,
    COUNT(*)              AS num_products,
    ROUND(AVG(rating), 3) AS avg_rating,
    ROUND(AVG(price), 2)  AS avg_price,
    ROUND(AVG(review_count), 0) AS avg_reviews
FROM apple_products
GROUP BY release_year
ORDER BY release_year;


-- ─────────────────────────────────────────────────────────────
-- 5.7  STOCK AVAILABILITY IMPACT on Reviews
-- ─────────────────────────────────────────────────────────────
-- Hypothesis: In-stock products get more reviews because more
-- people can buy and experience them.

SELECT
    in_stock,
    COUNT(*)                         AS num_products,
    ROUND(AVG(review_count), 1)      AS avg_reviews,
    ROUND(AVG(rating), 2)            AS avg_rating,
    ROUND(AVG(price), 2)             AS avg_price
FROM apple_products
GROUP BY in_stock;


-- ─────────────────────────────────────────────────────────────
-- 5.8  SPEC-LEVEL ANALYSIS – RAM vs Average Price
-- ─────────────────────────────────────────────────────────────
-- Business Question: Do higher-RAM products cost significantly
--   more? Validates the pricing model.

SELECT
    ram,
    COUNT(*)              AS num_products,
    ROUND(AVG(price), 2)  AS avg_price,
    ROUND(AVG(rating), 2) AS avg_rating,
    ROUND(MIN(price), 2)  AS min_price,
    ROUND(MAX(price), 2)  AS max_price
FROM apple_products
GROUP BY ram
ORDER BY CAST(REPLACE(ram, 'GB', '') AS UNSIGNED);
-- Note: CAST removes 'GB' to sort numerically, not alphabetically


-- ─────────────────────────────────────────────────────────────
-- 5.9  WARRANTY vs CUSTOMER SATISFACTION
-- ─────────────────────────────────────────────────────────────
-- Business Question: Do products with longer warranties earn
--   better ratings?  Tests whether warranty signals quality.

SELECT
    warranty,
    COUNT(*)              AS num_products,
    ROUND(AVG(rating), 3) AS avg_rating,
    ROUND(AVG(price), 2)  AS avg_price,
    SUM(review_count)     AS total_reviews
FROM apple_products
GROUP BY warranty
ORDER BY
    CASE warranty
        WHEN '6 Months' THEN 1
        WHEN '1 Year'   THEN 2
        WHEN '2 Years'  THEN 3
    END;


-- ─────────────────────────────────────────────────────────────
-- 5.10  CPU CHIP PERFORMANCE ANALYSIS
-- ─────────────────────────────────────────────────────────────
-- Business Question: Which CPU chip is associated with the
--   highest prices and ratings?

SELECT
    cpu,
    COUNT(*)              AS num_products,
    ROUND(AVG(price), 2)  AS avg_price,
    ROUND(AVG(rating), 2) AS avg_rating,
    ROUND(AVG(battery_mAh), 0) AS avg_battery,
    ROUND(AVG(weight_grams), 0) AS avg_weight
FROM apple_products
GROUP BY cpu
ORDER BY avg_price DESC;


/* ============================================================
   SECTION 6  –  BUSINESS INSIGHTS  (see README for narrative)

   Quick summary of key findings from the queries above:

   1. [5.2] MacBook and iMac have the highest avg prices
      (~$1,900+), while AirPods are the most affordable
      category on average.

   2. [5.3] All six countries show balanced avg ratings
      (~3.0), indicating consistent global quality.

   3. [5.4] A subset of Ultra-Premium products (>$2,500)
      have ratings below 2.5 – a red flag for the product
      team. These need investigation.

   4. [5.7] In-stock products receive ~2x more reviews than
      out-of-stock ones, confirming inventory drives engagement.

   5. [5.6] Average rating has remained relatively flat
      across years (no significant YoY quality improvement).

   6. [5.8] Higher RAM directly correlates with higher
      average price – the pricing model is spec-justified.

   7. [5.9] Warranty length does NOT strongly correlate
      with rating – customers value product quality more than
      warranty terms.
============================================================ */


/* ============================================================
   SECTION 7  –  COMPREHENSIVE BUSINESS DASHBOARD QUERY
   A single CTE-based query that powers an executive dashboard
============================================================ */

WITH
category_stats AS (
    SELECT
        category,
        COUNT(*)                          AS total_products,
        ROUND(SUM(price), 2)              AS total_revenue,
        ROUND(AVG(price), 2)              AS avg_price,
        ROUND(AVG(rating), 2)             AS avg_rating,
        SUM(review_count)                 AS total_reviews,
        SUM(CASE WHEN in_stock THEN 1 ELSE 0 END) AS in_stock_count,
        SUM(CASE WHEN NOT in_stock THEN 1 ELSE 0 END) AS out_of_stock_count
    FROM apple_products
    GROUP BY category
),
category_revenue_rank AS (
    SELECT *,
        RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank,
        RANK() OVER (ORDER BY avg_rating DESC)    AS rating_rank,
        ROUND(100.0 * in_stock_count / total_products, 1) AS stock_pct,
        ROUND(100.0 * total_revenue /
            SUM(total_revenue) OVER (), 2)        AS revenue_share_pct
    FROM category_stats
)
SELECT
    revenue_rank,
    category,
    total_products,
    total_revenue,
    revenue_share_pct,
    avg_price,
    avg_rating,
    rating_rank,
    total_reviews,
    stock_pct,
    out_of_stock_count
FROM category_revenue_rank
ORDER BY revenue_rank;


/* ============================================================
   SECTION 8  –  PRICE TIER DISTRIBUTION REPORT
   How many products fall into each price tier per category?
============================================================ */

SELECT
    category,
    SUM(CASE WHEN price < 700                   THEN 1 ELSE 0 END) AS Budget,
    SUM(CASE WHEN price BETWEEN 700  AND 1500   THEN 1 ELSE 0 END) AS Mid_Range,
    SUM(CASE WHEN price BETWEEN 1501 AND 2500   THEN 1 ELSE 0 END) AS Premium,
    SUM(CASE WHEN price > 2500                  THEN 1 ELSE 0 END) AS Ultra_Premium,
    COUNT(*) AS total
FROM apple_products
GROUP BY category
ORDER BY category;


/* ============================================================
   SECTION 9  –  SELLER PERFORMANCE LEADERBOARD
   Ranks sellers by revenue, avg rating, and stock rate
============================================================ */

WITH seller_perf AS (
    SELECT
        seller_id,
        COUNT(*)              AS total_products,
        ROUND(SUM(price), 2)  AS total_revenue,
        ROUND(AVG(rating), 2) AS avg_rating,
        ROUND(AVG(price), 2)  AS avg_price,
        SUM(review_count)     AS total_reviews,
        ROUND(
            100.0 * SUM(CASE WHEN in_stock THEN 1 ELSE 0 END)
                  / COUNT(*), 1
        )                     AS stock_pct
    FROM apple_products
    GROUP BY seller_id
)
SELECT
    RANK() OVER (ORDER BY total_revenue DESC) AS seller_rank,
    seller_id,
    total_products,
    total_revenue,
    avg_price,
    avg_rating,
    total_reviews,
    stock_pct
FROM seller_perf
ORDER BY seller_rank
LIMIT 20;


/* ============================================================
   SECTION 10 – FINAL EXECUTIVE SUMMARY QUERY
   One query to rule them all – KPIs in a single row
============================================================ */

SELECT
    COUNT(*)                                AS total_records,
    COUNT(DISTINCT category)                AS unique_categories,
    COUNT(DISTINCT country_origin)          AS markets,
    COUNT(DISTINCT seller_id)               AS unique_sellers,
    ROUND(SUM(price), 2)                    AS total_catalog_value,
    ROUND(AVG(price), 2)                    AS avg_product_price,
    ROUND(AVG(rating), 2)                   AS avg_product_rating,
    SUM(review_count)                       AS total_customer_reviews,
    ROUND(100.0 * SUM(CASE WHEN in_stock THEN 1 ELSE 0 END)
        / COUNT(*), 1)                      AS pct_in_stock,
    MIN(release_year)                       AS oldest_release_year,
    MAX(release_year)                       AS newest_release_year
FROM apple_products;

-- ============================================================
--   END OF PROJECT
--   Next steps: Connect to Tableau / Power BI / Python
--   for visual dashboards using this cleaned, analysed data.
-- ============================================================

