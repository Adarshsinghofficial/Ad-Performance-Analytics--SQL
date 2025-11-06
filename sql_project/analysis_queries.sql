
-- Analysis SQL for table "ad_campaign_raw" in database "ad_campaigns.db"
-- NOTE: Columns with spaces or parentheses are quoted with double quotes.

/* 0) Peek schema */
PRAGMA table_info("ad_campaign_raw");

/* 1) Row count */
SELECT COUNT(*) AS total_rows FROM "ad_campaign_raw";

/* 2) Null counts for each column (replace column list as needed) */
-- Tip: List columns
-- PRAGMA table_info("ad_campaign_raw");
-- Example using some likely columns from your notebook (adjust if they differ):
SELECT
    SUM(CASE WHEN "Audience" IS NULL OR TRIM(CAST("Audience" AS TEXT)) = '' THEN 1 ELSE 0 END) AS null_Audience,
    SUM(CASE WHEN "Reach" IS NULL THEN 1 ELSE 0 END) AS null_Reach,
    SUM(CASE WHEN "Click-Through Rate (CTR)" IS NULL THEN 1 ELSE 0 END) AS null_CTR,
    SUM(CASE WHEN "Cost Per Click (CPC)" IS NULL THEN 1 ELSE 0 END) AS null_CPC
FROM "ad_campaign_raw";

/* 3) Basic descriptive stats (mean, min, max) */
SELECT
    AVG(CAST("Reach" AS REAL)) AS avg_reach,
    MIN(CAST("Reach" AS REAL)) AS min_reach,
    MAX(CAST("Reach" AS REAL)) AS max_reach
FROM "ad_campaign_raw";

-- If you have numeric columns like Impressions, Clicks, Conversions, Spend, you can add them similarly.
-- Example:
-- SELECT
--   AVG(CAST("Impressions" AS REAL)) AS avg_impressions,
--   AVG(CAST("Clicks" AS REAL)) AS avg_clicks,
--   AVG(CAST("Conversions" AS REAL)) AS avg_conversions,
--   AVG(CAST("Spend" AS REAL)) AS avg_spend
-- FROM "ad_campaign_raw";

/* 4) Top-N by Reach (e.g., top 10 audiences) */
SELECT "Audience", "Reach"
FROM "ad_campaign_raw"
WHERE "Reach" IS NOT NULL
ORDER BY CAST("Reach" AS REAL) DESC
LIMIT 10;

/* 5) Histogram-like binning of Reach (10 bins) */
WITH data AS (
  SELECT CAST("Reach" AS REAL) AS reach FROM "ad_campaign_raw" WHERE "Reach" IS NOT NULL
),
stats AS (
  SELECT MIN(reach) AS min_r, MAX(reach) AS max_r FROM data
),
bins AS (
  SELECT
    CASE
      WHEN (max_r - min_r) = 0 THEN 0
      ELSE CAST( (reach - min_r) * 10.0 / (max_r - min_r) AS INT )
    END AS bin_id
  FROM data, stats
)
SELECT bin_id, COUNT(*) AS count_in_bin
FROM bins
GROUP BY bin_id
ORDER BY bin_id;

/* 6) (Optional) Pearson correlation between two numeric columns (Reach vs CPC) */
-- SQLite has no built-in corr(), so we implement formula:
-- corr(X,Y) = (avg(XY) - avg(X)*avg(Y)) / (stddev(X)*stddev(Y))
WITH base AS (
  SELECT
    CAST("Reach" AS REAL) AS x,
    CAST("Cost Per Click (CPC)" AS REAL) AS y
  FROM "ad_campaign_raw"
  WHERE "Reach" IS NOT NULL AND "Cost Per Click (CPC)" IS NOT NULL
),
m AS (
  SELECT AVG(x) AS mx, AVG(y) AS my, AVG(x*y) AS mxy FROM base
),
sx AS (
  SELECT (AVG(x*x) - AVG(x)*AVG(x)) AS varx FROM base
),
sy AS (
  SELECT (AVG(y*y) - AVG(y)*AVG(y)) AS vary FROM base
)
SELECT
  ( (SELECT mxy FROM m) - (SELECT mx FROM m)*(SELECT my FROM m) ) /
  ( sqrt( (SELECT varx FROM sx) ) * sqrt( (SELECT vary FROM sy) ) ) AS corr_reach_cpc;

/* 7) Distinct values of Audience (for sanity) */
SELECT DISTINCT "Audience" FROM "ad_campaign_raw" ORDER BY 1;
