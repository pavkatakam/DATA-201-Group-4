# DATA 201 Final Project – Group 4: California Airbnb Market Analysis

A MySQL database and SQL analysis of Airbnb listings and guest reviews in **Los Angeles, San Diego, and San Francisco**, with an interactive Tableau dashboard. The project looks at pricing, availability, host activity, licensing, and review trends across the three cities.

**Course:** DATA 201 – Database Technologies for Data Intelligence Applications (Fall 2026)

**Team members:** Eleanor N. · Gulinigaer (Gulina) T. · Pavani K. · Zhirui (William) Y.

---

## Contents
1. [Data source](#data-source)
2. [Database schema](#database-schema)
3. [Setup: how to rebuild the database](#setup-how-to-rebuild-the-database)
4. [Repository files](#repository-files)
5. [Query index](#query-index)
6. [Tableau dashboard](#tableau-dashboard)
7. [Links](#links)

---

## Data source

All data comes from [Inside Airbnb](https://insideairbnb.com/get-the-data/) snapshots compiled on **June 15, 2026 (Los Angeles)**, **June 27, 2026 (San Diego)**, and **June 14, 2026 (San Francisco)**. Listing and review files for each city come from the same snapshot.

| File | Contents | In this repo? |
| --- | --- | --- |
| `listings_LA.csv`, `listings_SD.csv`, `listings_SF.csv` | One row per listing: host, neighbourhood, room type, price, minimum nights, license, availability | Yes |
| `reviews_LA.csv`, `reviews_SD.csv`, `reviews_SF.csv` | One row per guest review: listing, review ID, date, reviewer, comments | **No** – each file is 135–540 MB, above GitHub's 100 MB limit |

**Download the review files from [Inside Airbnb](https://insideairbnb.com/get-the-data/):** for Los Angeles, San Diego, and San Francisco, download the detailed review data (`reviews.csv.gz`), unzip it, rename the files `reviews_LA.csv`, `reviews_SD.csv`, and `reviews_SF.csv`, and place them in the same folder as `create_csv.py`. Use the detailed file, not the summary `reviews.csv`, which only has `listing_id` and `date`. The review files must come from the **same snapshot** as the listing files. Reviews from an older snapshot are mostly dropped during loading because their listings no longer exist, which leaves an incomplete Review table.

---

## Database schema

![ER diagram](airbnb_ER_diagram.png)

The MySQL Workbench model is in `airBnB_logical_diagram.mwb`.

| Table | Primary key | Foreign keys | Rows after loading |
| --- | --- | --- | --- |
| City | city_ID | – | 3 |
| Neighbourhood | neighbourhood_id | city_ID → City | 404 |
| Host | host_ID | – | 30,338 |
| Listing | listing_ID | host_ID → Host, neighbourhood_id → Neighbourhood | 64,627 |
| Reviewer | reviewer_ID | – | 2,555,054 |
| Review | review_ID | reviewer_ID → Reviewer, listing_ID → Listing | 3,243,806 |

`neighbourhood_id` is a surrogate key because some neighbourhood names (Chinatown, Marina, North Hills, South Park) exist in more than one city.

**`Clean_Listings` view:** joins Listing, Neighbourhood, and City and keeps listings priced $20–$5,000 per night. It removes placeholder and extreme prices, as well as listings with no price. Queries about price use this view; queries that only count listings or reviews use the base tables.

---

## Setup: how to rebuild the database

**Requirements:** MySQL 8.0 (with MySQL Workbench), Python 3, and these Python packages:

```
pip install pandas sqlalchemy pymysql
```

**Run the files in this order.** Each step depends on the one before it.

| Step | File | Run in | What it does |
| --- | --- | --- | --- |
| 1 | `airBnB.sql` | MySQL Workbench | Creates the `group_project` database and all six tables, and inserts the 3 cities |
| 2 | `create_csv.py` | Terminal: `python create_csv.py` | Loads the CSV data into the tables (hosts, neighbourhoods, listings, then reviewers and reviews) |
| 3 | `view_clean_listings.sql` | MySQL Workbench | Creates the `Clean_Listings` view used by the price queries |
| 4 | `index.sql` | MySQL Workbench | Creates indexes that make the review-date and price queries run faster |

**Before step 2:**
- Open `create_csv.py` and replace the placeholder connection string with your own MySQL username, password, port, and database name (`group_project`).
- Put all six CSV files (3 listings + 3 reviews) in the same folder as the script, and run it from that folder.
- Loading reviews reads about 960 MB of CSV into memory. Close other applications first; the step can take several minutes.

**Notes:**
- `airBnB.sql` starts with `DROP DATABASE IF EXISTS group_project;`. Re-running it **deletes all loaded data**. Only re-run it to rebuild from scratch.
- `create_csv.py` clears its tables before loading, so it is safe to re-run on its own.
- Running `index.sql` a second time gives a "Duplicate key name" error because the indexes already exist. Drop them first (for example `DROP INDEX idx_review_date_listing ON Review;`) if you need to rebuild them.

**Check the load** by comparing these counts with the table above:

```sql
SELECT 'Neighbourhood', COUNT(*) FROM group_project.Neighbourhood
UNION ALL SELECT 'Host',    COUNT(*) FROM group_project.Host
UNION ALL SELECT 'Listing', COUNT(*) FROM group_project.Listing
UNION ALL SELECT 'Review',  COUNT(*) FROM group_project.Review;
```

**Workbench tip:** queries on the Review table can run longer than Workbench's default 30-second timeout ("Error 2013: Lost connection"). Raise it under Edit → Preferences → SQL Editor → *DBMS connection read timeout*.

---

## Repository files

### Database and data loading
| File | Description |
| --- | --- |
| `airBnB.sql` | Schema: creates the database, tables, keys, and City rows |
| `create_csv.py` | Python loader: reads the listing and review CSVs, cleans IDs and duplicates, and inserts them into MySQL |
| `view_clean_listings.sql` | Creates the `Clean_Listings` view ($20–$5,000 per night) |
| `index.sql` | Creates three indexes: Review(date, listing_ID), Listing(room_type, price, neighbourhood_id), Listing(host_ID, price) |
| `airBnB_logical_diagram.mwb` | MySQL Workbench model of the schema |
| `airbnb_ER_diagram.png` | ER diagram image |
| `listings_LA.csv`, `listings_SD.csv`, `listings_SF.csv` | Listing data for each city |

### SQL queries and results
| Member | Files |
| --- | --- |
| Eleanor | `Eleanor's SQL Queries - Mid and Final.pdf` (all 7 queries: code, results, insights) · `Eleanor's SQL Queries.pdf` (mid-presentation version) |
| Gulina | `Gulina's_Final_Query&Visualization.zip` (contains `Gulina_SQL_Queries.sql`, query result CSVs, and a PDF of queries and visualizations) · `Gulina_SQL_Queries_midterm.pdf` (mid-presentation version) |
| Pavani | `Pavani's Final SQL queries.pdf` · `Pavani's SQL midpresentation queries.pdf` |
| William | `DATA201_William_Queries.sql` · `DATA201_SQL_Queries_William.pdf` · `DATA201_William_Query_Output.pdf` · `DATA201_William_Database_Setup.sql` (schema checks: `SHOW` statements for the view and tables) |

### Tableau
| File | Description |
| --- | --- |
| `Group 4 Final Dashboard.twbx` | **Final combined dashboard used in the presentation** (see below) |
| `Gulina_Tableau_Dashboard-2.twbx` | Gulina's individual dashboard |
| `DATA 201 - Group Project- PK.twbx` | Pavani's individual dashboard |
| `Eleanor's Dashboard.twbx` | Eleanor's individual dashboard |
| `William_Budget_by_City.twbx`, `William_Budget_by_City_Fixed.twbx`, `DATA201_William_Tableau_Guide.txt` | William's budget dashboard files and build guide |

### Links
| File | Description |
| --- | --- |
| `Group 4's Technical Report` | Link to the technical report (Google Docs) |
| `Final Presentation Link` | Link to the final presentation slides (Google Slides) |

---

## Query index

Each member wrote 2 basic and 5 advanced queries. Full SQL code, result screenshots, and insights are in each member's query PDF (see Repository files). The group's advanced queries cover **subqueries (scalar, correlated, in FROM), CTEs, window functions, views, and indexing**.

### Eleanor
| # | Question | Technique |
| --- | --- | --- |
| Basic 1 | Which neighbourhood names appear in more than one city? | GROUP BY, HAVING, COUNT(DISTINCT) |
| Basic 2 | Who are the top 10 hosts by number of listings? | JOIN, GROUP BY, LIMIT |
| Advanced 1 | How does each city's average price compare to the overall average? | Scalar subqueries |
| Advanced 2 | How many hosts have never received a review? | Correlated subquery (NOT EXISTS) |
| Advanced 3 | How has review activity changed year over year in each city? | CTEs + window function LAG |
| Advanced 4 | How many neighbourhoods hold half of each city's listings? | CTEs + RANK + running total (SUM OVER with frame) |
| Advanced 5 | Are licensed listings priced higher than unlicensed ones? | CTE + CASE WHEN |

### Gulina
| # | Question | Technique |
| --- | --- | --- |
| Basic 1 | How do prices differ by city and room type? | GROUP BY, MIN/AVG/MAX |
| Basic 2 | Which neighbourhoods have the most entire-home stays within a $200, 7-night budget? | WHERE, GROUP BY, COUNT |
| Advanced 3 | What share of listings allow stays of 7 nights or less? | View (`Traveler_Market_Snapshot`) |
| Advanced 4 | What is the price gap between entire homes and private rooms by neighbourhood? | Subqueries in FROM + JOIN |
| Advanced 5 | How do prices differ across minimum-stay groups? | CTE + CASE WHEN |
| Advanced 6 | Does the average price represent the typical (median) price? | Window functions (ROW_NUMBER, COUNT/AVG OVER) |
| Advanced 7 | How do minimum-stay requirements differ by host portfolio size? | CTEs |

### Pavani
| # | Question | Technique |
| --- | --- | --- |
| Basic 1 | How are listings distributed across annual availability tiers? | CASE WHEN, GROUP BY |
| Basic 2 | Who are the 10 most active reviewers? | JOIN, COUNT(DISTINCT) |
| Advanced 3 | Which neighbourhoods (20+ listings) have the highest prices and lowest availability? | View (`Neighborhood_Market_Stats`) |
| Advanced 4 | Which reviewers have left reviews in all 3 cities? | Correlated subqueries (EXISTS) |
| Advanced 5 | Which hosts manage more than 10 listings, and how many reviews do they have? | CTE + LEFT JOIN |
| Advanced 6 | What are the 3 most expensive listings in each city? | CTE + DENSE_RANK, AVG OVER |
| Advanced 7 | How much faster are review-date queries with a composite index? | Indexing (EXPLAIN before/after) |

### William
| # | Question | Technique |
| --- | --- | --- |
| Basic 1 | How large is each city's comparison group? | CTE, GROUP BY |
| Basic 2 | What price range does the cleaned sample cover? | CTE, MIN/MAX |
| Advanced 1 | How much of each city's inventory fits a $150 budget? | CTE + conditional aggregation |
| Advanced 2 | Which cities beat the pooled $150 benchmark? | CTEs + comparison to pooled benchmark |
| Advanced 3 | What is a typical listing price when the upper tail is long? | CTE + ROW_NUMBER, COUNT OVER (median) |
| Advanced 4 | Where does raising the budget from $150 to $200 unlock the most inventory? | CTE + DENSE_RANK |
| Advanced 5 | Dashboard export: inventory and share at four budgets | CTE + UNION ALL |

---

## Tableau dashboard

**`Group 4 Final Dashboard.twbx`** is a packaged workbook. All data sources are saved as **extracts**, so it opens in Tableau Desktop or Tableau Reader **without a MySQL connection**.

| Dashboard tab | Owner | Visualizations |
| --- | --- | --- |
| 1. Prices | Gulina | Candidate listings by neighbourhood (budget and max-stay parameters) · Room-type price heatmap (minimum-listings parameter) |
| 2. Availability & Neighborhood Pricing | Pavani | Availability tiers by city · Top 10 priciest neighbourhoods (click a tier to filter) |
| 3. Reviews & Licensing | Eleanor | Reviews per year by city · Average nightly price by license status (click a city to filter) |

To refresh an extract against your own database, MySQL must be running with the `group_project` database loaded (see Setup). For the presentation, use **Window → Presentation Mode** (F7).

---

## Links
- Technical report: https://docs.google.com/document/d/12HIN5MP6EQ0zQsrTU3tdPYnSzj4jRNjSH1LNiLR-PH8/edit?usp=sharing
- Final presentation: https://docs.google.com/presentation/d/1scl4bzB-P7cjpi1iCwk5aUwzUK2NXmBk3rdPUGDCy8Q/edit?usp=sharing
- Inside Airbnb data (listings and reviews): https://insideairbnb.com/get-the-data/
