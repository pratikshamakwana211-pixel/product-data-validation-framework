/* ============================================================
   PROJECT 4: FMCG PRODUCT DATA CODING — VALIDATION FRAMEWORK
   Author: Pratiksha Makwana
   Tool: SQL (MySQL / PostgreSQL compatible)
   Dataset: product_coding_dataset.csv (1,215 product records)

   CONTEXT: This project recreates the validation framework I use
   in my day-to-day role as a Market Research Analyst at TCS,
   where I research FMCG products, code their attributes into a
   research database (OGRDS), and validate the coded data for
   accuracy before client delivery. All data here is generic/
   synthetic — no client or company-confidential information.
   ============================================================ */

CREATE TABLE product_coding (
    ProductCode VARCHAR(20),
    ProductName VARCHAR(100),
    Category VARCHAR(30),
    PackagingType VARCHAR(30),
    ClaimTag VARCHAR(50),
    ListedPriceINR DECIMAL(10,2),
    CodingDate DATE,
    CodedBy VARCHAR(20),
    ReviewStatus VARCHAR(20)
);


/* ============================================================
   SECTION A: THE VALIDATION FRAMEWORK
   (This is the actual checklist-style logic used to QA
   product data before it's marked "Validated" for client delivery)
   ============================================================ */

-- A1: Duplicate product code check (should never happen — primary key integrity)
SELECT ProductCode, COUNT(*) AS occurrences
FROM product_coding
GROUP BY ProductCode
HAVING COUNT(*) > 1;

-- A2: Possible duplicate PRODUCTS under different codes
-- (catches formatting inconsistencies — e.g. "Greek Yogurt 400g" vs "GREEK YOGURT 400G")
SELECT UPPER(TRIM(ProductName)) AS normalized_name, COUNT(*) AS num_entries,
       GROUP_CONCAT(ProductCode) AS product_codes
FROM product_coding
GROUP BY normalized_name
HAVING COUNT(*) > 1;

-- A3: Price anomaly detection — flag prices statistically inconsistent with category norms
SELECT p.ProductCode, p.ProductName, p.Category, p.ListedPriceINR,
       cat_avg.avg_category_price,
       ROUND(p.ListedPriceINR / cat_avg.avg_category_price, 1) AS price_vs_category_avg_ratio
FROM product_coding p
JOIN (
    SELECT Category, AVG(ListedPriceINR) AS avg_category_price
    FROM product_coding
    GROUP BY Category
) cat_avg ON p.Category = cat_avg.Category
WHERE p.ListedPriceINR > cat_avg.avg_category_price * 3  -- flag if 3x above category average
ORDER BY price_vs_category_avg_ratio DESC;

-- A4: Category consistency check — products whose name suggests one category
-- but were coded into another (simple keyword-based cross-check)
SELECT ProductCode, ProductName, Category
FROM product_coding
WHERE (ProductName LIKE '%Shampoo%' OR ProductName LIKE '%Toothpaste%' OR ProductName LIKE '%Soap%'
       OR ProductName LIKE '%Lotion%' OR ProductName LIKE '%Sunscreen%' OR ProductName LIKE '%Face Wash%')
  AND Category != 'Personal Care';

-- A5: Missing or incomplete claim tags (completeness check)
SELECT Category, 
       COUNT(*) AS total_products,
       SUM(CASE WHEN ClaimTag = 'None Listed' THEN 1 ELSE 0 END) AS missing_claims,
       ROUND(100.0 * SUM(CASE WHEN ClaimTag = 'None Listed' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_missing
FROM product_coding
GROUP BY Category
ORDER BY pct_missing DESC;

-- A6: Records still pending review or flagged — action list for the analyst
SELECT ReviewStatus, COUNT(*) AS num_records,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM product_coding), 1) AS pct_of_total
FROM product_coding
GROUP BY ReviewStatus;

-- A7: Coder-level quality check — which analyst has the highest rate of flagged records?
-- (used for QA feedback / training needs identification)
SELECT CodedBy,
       COUNT(*) AS total_coded,
       SUM(CASE WHEN ReviewStatus = 'Flagged' THEN 1 ELSE 0 END) AS flagged_count,
       ROUND(100.0 * SUM(CASE WHEN ReviewStatus = 'Flagged' THEN 1 ELSE 0 END) / COUNT(*), 1) AS flagged_rate_pct
FROM product_coding
GROUP BY CodedBy
ORDER BY flagged_rate_pct DESC;


/* ============================================================
   SECTION B: PRODUCTIVITY & COVERAGE INSIGHTS
   ============================================================ */

-- B1: Coding volume by category
SELECT Category, COUNT(*) AS products_coded
FROM product_coding
GROUP BY Category
ORDER BY products_coded DESC;

-- B2: Daily coding throughput (productivity tracking)
SELECT CodingDate, COUNT(*) AS products_coded_that_day
FROM product_coding
GROUP BY CodingDate
ORDER BY CodingDate;

-- B3: Packaging type distribution (useful for client-side packaging trend reporting)
SELECT PackagingType, COUNT(*) AS num_products,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM product_coding), 1) AS pct_share
FROM product_coding
GROUP BY PackagingType
ORDER BY num_products DESC;

-- B4: Claim tag frequency — which marketing claims are most common across products
SELECT ClaimTag, COUNT(*) AS num_products
FROM product_coding
WHERE ClaimTag != 'None Listed'
GROUP BY ClaimTag
ORDER BY num_products DESC;

-- B5: Validation completion rate by analyst (QA productivity view)
SELECT CodedBy,
       COUNT(*) AS total_assigned,
       SUM(CASE WHEN ReviewStatus = 'Validated' THEN 1 ELSE 0 END) AS validated,
       ROUND(100.0 * SUM(CASE WHEN ReviewStatus = 'Validated' THEN 1 ELSE 0 END) / COUNT(*), 1) AS completion_rate_pct
FROM product_coding
GROUP BY CodedBy
ORDER BY completion_rate_pct DESC;
