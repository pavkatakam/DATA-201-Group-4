-- Basic 1 • How large is each city's comparison group?
WITH listings AS (
    SELECT v.city_id, c.name AS city, v.price AS nightly_usd
    FROM clean_listings AS v
    JOIN City AS c ON c.city_id = v.city_id
    WHERE v.price IS NOT NULL
)
SELECT city_id, city, COUNT(*) AS listing_count
FROM listings
GROUP BY city_id, city
ORDER BY listing_count DESC, city_id;

-- Basic 2 • What price range does the cleaned sample cover?
WITH listings AS (
    SELECT v.city_id, c.name AS city, v.price AS nightly_usd
    FROM clean_listings AS v
    JOIN City AS c ON c.city_id = v.city_id
    WHERE v.price IS NOT NULL
)
SELECT city_id, city, MIN(nightly_usd) AS min_usd,
       ROUND(AVG(nightly_usd), 2) AS mean_usd, MAX(nightly_usd) AS max_usd
FROM listings
GROUP BY city_id, city
ORDER BY mean_usd, city_id;

-- Advanced 1 • How much of each city's inventory fits a $150 budget?
WITH listings AS (
    SELECT v.city_id, c.name AS city, v.price AS nightly_usd
    FROM clean_listings AS v
    JOIN City AS c ON c.city_id = v.city_id
    WHERE v.price IS NOT NULL
)
SELECT city_id, city, COUNT(*) AS total_listings,
       SUM(CASE WHEN nightly_usd <= 150 THEN 1 ELSE 0 END) AS within_budget,
       ROUND(100.0 * AVG(CASE WHEN nightly_usd <= 150 THEN 1 ELSE 0 END), 1) AS pct_within_budget
FROM listings
GROUP BY city_id, city
ORDER BY pct_within_budget DESC, city_id;

-- Advanced 2 • Which cities beat the pooled $150 benchmark?
WITH listings AS (
    SELECT v.city_id, c.name AS city, v.price AS nightly_usd
    FROM clean_listings AS v
    JOIN City AS c ON c.city_id = v.city_id
    WHERE v.price IS NOT NULL
), city_rates AS (
    SELECT city_id, city, AVG(CASE WHEN nightly_usd <= 150 THEN 1.0 ELSE 0 END) AS city_share
    FROM listings GROUP BY city_id, city
), benchmark AS (
    SELECT AVG(CASE WHEN nightly_usd <= 150 THEN 1.0 ELSE 0 END) AS pooled_share
    FROM listings
)
SELECT r.city, ROUND(100 * r.city_share, 1) AS city_pct,
       ROUND(100 * b.pooled_share, 1) AS pooled_pct,
       ROUND(100 * (r.city_share - b.pooled_share), 1) AS gap_pp
FROM city_rates AS r CROSS JOIN benchmark AS b
WHERE r.city_share > (SELECT pooled_share FROM benchmark)
ORDER BY gap_pp DESC, r.city_id;

-- Advanced 3 • What is a typical listing price when the upper tail is long?
WITH listings AS (
    SELECT v.city_id, c.name AS city, v.price AS nightly_usd
    FROM clean_listings AS v
    JOIN City AS c ON c.city_id = v.city_id
    WHERE v.price IS NOT NULL
), ranked AS (
    SELECT city_id, city, nightly_usd,
           ROW_NUMBER() OVER (PARTITION BY city_id ORDER BY nightly_usd) AS rn,
           COUNT(*) OVER (PARTITION BY city_id) AS n
    FROM listings
)
SELECT city_id, city, ROUND(AVG(nightly_usd), 2) AS median_usd
FROM ranked
WHERE rn IN (FLOOR((n + 1) / 2), FLOOR((n + 2) / 2))
GROUP BY city_id, city
ORDER BY median_usd, city_id;

-- Advanced 4 • Where does raising the budget from $150 to $200 unlock the most inventory?
WITH listings AS (
    SELECT v.city_id, c.name AS city, v.price AS nightly_usd
    FROM clean_listings AS v
    JOIN City AS c ON c.city_id = v.city_id
    WHERE v.price IS NOT NULL
), expansion AS (
    SELECT city_id, city, COUNT(*) AS total_listings,
           SUM(CASE WHEN nightly_usd > 150 AND nightly_usd <= 200 THEN 1 ELSE 0 END) AS added_listings
    FROM listings GROUP BY city_id, city
)
SELECT city_id, city, added_listings,
       ROUND(100.0 * added_listings / total_listings, 1) AS gain_pp,
       DENSE_RANK() OVER (ORDER BY added_listings / total_listings DESC) AS gain_rank
FROM expansion ORDER BY gain_rank, city_id;

-- Advanced 5 • Dashboard export: inventory and share at four budgets
WITH listings AS (
    SELECT v.city_id, c.name AS city, v.price AS nightly_usd
    FROM clean_listings AS v
    JOIN City AS c ON c.city_id = v.city_id
    WHERE v.price IS NOT NULL
), budgets AS (
    SELECT 100 AS budget_usd UNION ALL SELECT 150
    UNION ALL SELECT 200 UNION ALL SELECT 250
)
SELECT l.city_id, l.city, b.budget_usd, COUNT(*) AS total_listings,
       SUM(CASE WHEN l.nightly_usd <= b.budget_usd THEN 1 ELSE 0 END) AS within_budget,
       1.0 * SUM(CASE WHEN l.nightly_usd <= b.budget_usd THEN 1 ELSE 0 END)
           / COUNT(*) AS within_budget_share
FROM listings AS l CROSS JOIN budgets AS b
GROUP BY l.city_id, l.city, b.budget_usd
ORDER BY l.city_id, b.budget_usd;
