# 🍎 Apple Products Sales & Performance Analysis
### A Complete SQL + EDA Portfolio Project

![SQL](https://img.shields.io/badge/SQL-PostgreSQL%20%7C%20MySQL%20%7C%20SQLite-blue)
![Dataset](https://img.shields.io/badge/Dataset-100%2C000%20rows-green)
![Level](https://img.shields.io/badge/Level-Beginner%20to%20Intermediate-orange)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen)

---

## 📋 Table of Contents
1. [Business Problem](#business-problem)
2. [Dataset Overview](#dataset-overview)
3. [Project Structure](#project-structure)
4. [Key Business Insights](#key-business-insights)
5. [Recommendations](#recommendations)
6. [SQL Techniques Covered](#sql-techniques-covered)
7. [How to Run](#how-to-run)
8. [Interview Prep Q&A](#interview-prep-qa)
9. [Author](#author)

---

## 🎯 Business Problem

Apple Inc. manages a diverse product portfolio spanning six major categories across six global markets. The business needs to answer critical questions:

- **Which product categories are the top revenue drivers?**
- **Are high-priced products justifying their cost with high ratings?**
- **Which markets (countries) need urgent sales strategy attention?**
- **How has product pricing evolved from 2015 to 2024?**
- **Which sellers are the highest performers on the platform?**
- **Does warranty length impact customer satisfaction?**

This project simulates a real Data Analyst's workflow at a tech company — cleaning raw data, writing production-grade SQL, and translating numbers into actionable business decisions.

---

## 📦 Dataset Overview

| Property        | Value                                    |
|-----------------|------------------------------------------|
| **Rows**        | 100,000                                  |
| **Columns**     | 20                                       |
| **Time Period** | 2015 – 2024                              |
| **Categories**  | iPhone, iPad, iMac, MacBook, AirPods, Apple Watch |
| **Markets**     | India, USA, Germany, China, Japan, UK    |
| **Price Range** | $300 – $3,500                            |
| **Rating Range**| 1.0 – 5.0                                |

### Column Dictionary

| Column          | Type        | Description                                      |
|-----------------|-------------|--------------------------------------------------|
| `product_id`    | VARCHAR     | Unique product identifier (Primary Key)          |
| `category`      | VARCHAR     | Product line (iPhone, iPad, etc.)                |
| `model_name`    | VARCHAR     | Specific model code                              |
| `release_year`  | INT         | Year the product was released (2015–2024)        |
| `price`         | DECIMAL     | Retail price in USD                              |
| `rating`        | DECIMAL     | Customer rating (1.0 = worst, 5.0 = best)        |
| `color`         | VARCHAR     | Color variant (Space Gray, Red, etc.)            |
| `storage`       | VARCHAR     | Storage capacity (32GB to 2TB)                   |
| `ram`           | VARCHAR     | RAM size (4GB to 32GB)                           |
| `cpu`           | VARCHAR     | Processor chip (A14, A15, A16, M1, M2, M3)       |
| `gpu`           | VARCHAR     | GPU model                                        |
| `screen_size`   | VARCHAR     | Screen size in inches                            |
| `battery_mAh`   | INT         | Battery capacity in milliamp-hours               |
| `weight_grams`  | INT         | Product weight in grams                          |
| `dimensions_mm` | VARCHAR     | Physical dimensions string                       |
| `warranty`      | VARCHAR     | Warranty period (6 Months / 1 Year / 2 Years)    |
| `country_origin`| VARCHAR     | Market country                                   |
| `seller_id`     | VARCHAR     | Seller identifier                                |
| `in_stock`      | BOOLEAN     | Whether product is currently in stock            |
| `review_count`  | INT         | Number of customer reviews                       |

---

## 📁 Project Structure

```
apple-products-sql-eda/
│
├── apple_products_sql_eda_project.sql   ← Main SQL file (all 10 sections)
├── apple_products_dataset_100k.csv      ← Raw dataset
└── README.md                            ← This file
```

---

## 💡 Key Business Insights

### 1. Revenue Distribution is Balanced Across Categories
All six product categories contribute roughly equally to total revenue (~16–17% each), meaning Apple has successfully diversified its product portfolio. No single line dominates.

**Implication:** No single category carries disproportionate risk. However, MacBook and iMac have the highest average prices, making them the most sensitive to economic downturns.

---

### 2. Premium Products Have a Rating Problem
Products priced above $2,500 that have ratings below 2.5 were identified as **"bad value" anomalies**. These exist across categories and likely represent:
- Overpriced older models still listed at launch price
- Products with manufacturing defects that weren't pulled

**Implication:** Immediate product review team action needed. A $3,000 product with a 1.8 rating destroys brand trust.

---

### 3. Stock Availability Directly Drives Engagement
In-stock products receive **approximately 2× more reviews** than out-of-stock products, confirming that inventory is a direct lever for customer engagement and brand visibility.

**Implication:** Inventory management is a *marketing function*, not just logistics. Stocking popular products = more organic reviews = higher visibility.

---

### 4. Higher RAM = Higher Price (Pricing Model is Validated)
Average price rises consistently from 4GB RAM products to 32GB RAM products, confirming that Apple's spec-based pricing model is internally consistent and customers perceive spec upgrades as worth the premium.

---

### 5. Year-over-Year Ratings Are Flat
Customer average ratings have not meaningfully improved from 2015 to 2024, hovering around 3.0. This suggests Apple is maintaining but not dramatically improving perceived quality from the customer's perspective.

**Implication:** Quality improvement initiatives should be publicised better if they exist — or R&D should focus on customer experience improvements.

--- 

### 6. Warranty Does Not Drive Satisfaction
Products with 6-month warranties show similar average ratings to 2-year warranty products. Customers rate based on **product quality**, not warranty terms.

**Implication:** Extending warranty is not a shortcut to better reviews. Product quality improvements will move the needle; warranty extensions alone will not.

---

## ✅ Recommendations

| # | Recommendation | Priority | Based On |
|---|----------------|----------|----------|
| 1 | **Audit Ultra-Premium low-rated products** — investigate models priced > $2,500 with rating < 2.5. Decide: price cut, pull, or fix. | 🔴 High | Section 5.4 |
| 2 | **Prioritise restocking high-rated, out-of-stock products** — these are leaving review volume and revenue on the table. | 🔴 High | Section 5.7 |
| 3 | **Targeted marketing for Value Champions** — high-rating, low-price products have the best value scores. Feature them in budget-conscious market campaigns. | 🟡 Medium | Section 5.5 |
| 4 | **Investigate flat rating trend** — commission customer research to understand why ratings haven't improved despite newer chips and hardware. | 🟡 Medium | Section 5.6 |
| 5 | **Price consistency check for sellers** — some sellers price products significantly above category averages. Standardise price guardrails. | 🟢 Low | Section 4.3 |
| 6 | **Localise warranty offers** — since warranty doesn't drive ratings, consider converting warranty budget to product improvements or price reductions in price-sensitive markets (India, China). | 🟢 Low | Section 5.9 |

---

## 🛠️ SQL Techniques Covered

| Technique                      | Section | Purpose                                      |
|-------------------------------|---------|----------------------------------------------|
| `GROUP BY` + Aggregations      | 4.1     | Revenue by category                          |
| `HAVING` clause                | 4.2     | Filter aggregated results                    |
| Subqueries                     | 4.3     | Compare to category average                  |
| CTEs (`WITH` clause)           | 4.4     | Top-3 products per category                  |
| `ROW_NUMBER` Window Function   | 4.5     | Unique sequential rank                       |
| `RANK` Window Function         | 4.5     | Rank with gaps on ties                       |
| `DENSE_RANK` Window Function   | 4.5     | Rank without gaps on ties                    |
| Running Total (`SUM OVER`)     | 4.6     | Cumulative revenue year-over-year            |
| `LAG` Window Function          | 4.7     | Year-over-year price change                  |
| `CASE WHEN`                    | 4.8     | Product segmentation                         |
| `INNER JOIN` (Self-Join)       | 4.9     | Compare similar products                     |
| `LEFT JOIN`                    | 4.10    | Seller analysis                              |
| NULL detection                 | 3.1     | Data quality check                           |
| Duplicate detection            | 3.2     | Data integrity                               |
| Outlier detection              | 3.4     | Statistical data cleaning                    |
| `STDDEV` function              | 3.4     | Identify price outliers                      |
| Multi-CTE chaining             | 7       | Executive dashboard                          |
| Pivot with `CASE WHEN + SUM`   | 8       | Price tier distribution                      |

---

## ▶️ How to Run

### Option 1: PostgreSQL
```sql
-- 1. Create the table (Section 0 of SQL file)
-- 2. Load the CSV:
COPY apple_products
FROM '/your/path/apple_products_dataset_100k.csv'
CSV HEADER ENCODING 'UTF8';

-- 3. Run any query from the SQL file
```

### Option 2: MySQL
```sql
-- Use LOAD DATA INFILE after creating the table:
LOAD DATA INFILE '/your/path/apple_products_dataset_100k.csv'
INTO TABLE apple_products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
```

### Option 3: SQLite (easiest for beginners)
```bash
sqlite3 apple.db
.mode csv
.import apple_products_dataset_100k.csv apple_products
-- Then run queries normally
```

### Option 4: Python + pandas (for EDA without SQL)
```python
import pandas as pd
df = pd.read_csv('apple_products_dataset_100k.csv')
print(df.describe())
print(df.groupby('category')['price'].mean())
```
## 📊 Sample Dataset

Due to file size limitations, the full dataset is not included.

You can:
- Generate synthetic data
- Or use your own dataset

---

## 👤 Author

**Dinesh R**
- Email: dinesh1812003@gmail.com

---

*This project was built as part of a Data Analytics portfolio. Dataset is synthetic and for educational purposes only.*
