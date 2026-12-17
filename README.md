# Netflix Catalog Analysis | SQL Server & Power BI

An end-to-end data analytics portfolio project examining the composition, historical release patterns and metadata quality of a Netflix catalog dataset containing **8,807 unique titles**.

The project combines SQL-based data cleaning, exploratory data analysis and validation with a three-page interactive Power BI report. It demonstrates how structured data can be transformed into meaningful, decision-supporting insights.

![Executive Overview](Final%20Executive%20Overview.png)

## 1. Business Objectives

- Evaluate the distribution of movies and TV shows across the catalog.
- Identify the most represented genres, countries, directors and cast members.
- Examine historical release patterns and annual additions to the catalog.
- Compare genre representation across the 2000s and 2010s.
- Analyze content ratings, movie runtimes and TV show season counts.
- Identify data quality issues and document analytical limitations.

## 2. Dataset Overview
**Dataset Source:** [Netflix Movies and TV Shows](https://www.kaggle.com/datasets/shivamb/netflix-shows)
**Contributor:** Shivam Bansal
**Dataset License:** CCO: Public Domain

The dataset contains historical Netflix catalog metadata, including titles, content types, release years, dates added, countries, genres, directors, cast, content ratings and durations.

| Metric | Result |
|---|---:|
| Unique titles | 8,807 |
| Movies | 6,131 (69.62%) |
| TV shows | 2,676 (30.38%) |
| Distinct genres | 42 |
| Distinct nonblank countries | 122 |
| Genre assignments | 19,323 |
| Valid country assignments | 10,012 |

The historical snapshot extends through 2021. A title may belong to multiple genres or be associated with multiple countries; assignment counts are therefore not the same as unique title counts.

<!-- Before publishing, add the original dataset's source URL, author and license here. Confirm that the license permits redistribution before uploading the CSV. -->

## 3. Tools and Technical Skills

| Tool | Application |
|---|---|
| Microsoft SQL Server | Data storage, cleaning, transformation and analysis |
| SQL Server Management Studio (SSMS) | SQL development and validation |
| Power Query | Data preparation and type conversion |
| Microsoft Power BI | Data modeling, interactive reporting and visualization |
| DAX | Measures, calculated columns, percentages and KPI calculations |

**SQL techniques:** Common Table Expressions (CTEs), joins, subqueries, conditional aggregation, window functions (`ROW_NUMBER`, `LAG`), `STRING_SPLIT`, `CROSS APPLY`, `TRY_CAST`, `TRY_CONVERT`, `NULLIF`, `COALESCE` and reusable views.

**Power BI techniques:** One-to-many relationships, distinct-count measures, filter context, calculated columns, visual interactions, slicers, custom sorting and KPI cards.

## 4. Data Cleaning and Validation

Three reusable SQL views support the analysis:

| View | Purpose |
|---|---|
| `dbo.Netflix_Titles_cleaned` | Preserves source records and corrects misplaced duration values |
| `dbo.Netflix_Title_Genres` | Expands comma-separated genre values into individual title–genre assignments |
| `dbo.Netflix_Genre_Growth` | Calculates genre counts, absolute change and percentage change across release decades |

### Data quality findings

- Confirmed that all 8,807 title IDs are unique and non-null.
- Recovered three movie durations incorrectly stored in the rating column. The source data was preserved, and missing ratings were not fabricated.
- Converted movie runtimes and TV season counts into numeric values for analysis.
- Trimmed and split multi-value genre, country, director and cast fields.
- Excluded blank country assignments from country analyses.
- Used safe conversions and division-by-zero handling where appropriate.

| Validation check | Result |
|---|---:|
| Missing or duplicate title IDs | 0 |
| Missing release years | 0 |
| Valid movie durations | 6,131 / 6,131 |
| Valid TV show season counts | 2,676 / 2,676 |
| Missing ratings after correction | 7 |
| Missing director information | 2,634 (29.91%) |
| Missing cast information | 825 (9.37%) |
| Missing country information | 831 (9.44%) |
| Missing addition dates | 98 |
| Blank country assignments excluded | 7 |

## 5. SQL Analysis

The [SQL script](Netflix_Queries.sql) covers the following analytical areas:

- **Catalog composition:** Movie and TV show counts and proportions.
- **Historical trends:** Release year and decade distributions, annual additions, year-over-year changes and growth consistency.
- **Genre analysis:** Genre representation within the catalog, absolute differences and percentage-point shifts between release decades.
- **Geography:** Top countries and country representation, including U.S.-associated, other known-country and unknown-country content.
- **Director and cast analysis:** Individual credits, title counts, rankings and missing-data assessment.
- **Content ratings:** Rating distribution and mature-content composition.
- **Duration analysis:** Movie runtime statistics, runtime categories, extreme values and average runtime by genre and decade.
- **Season analysis:** TV show season counts, distribution, rankings and average season counts by genre and decade.
- **Data validation:** Title uniqueness, completeness, numeric conversions and multi-value field extraction.

## 6. Power BI Report

### Page 1 — Executive Overview

Provides a high-level view of the catalog, including title counts, content mix, distinct genres and countries, mature-content percentage, leading genres and countries, and annual additions by content type.

### Page 2 — Content Analysis

Examines content ratings, geographic composition, movie runtime distributions and TV show season distributions. KPI cards summarize average runtime, average season count and geographic categories.

![Content Analysis](Final%20Content%20Analysis.png)

### Page 3 — Catalog Trends

Compares original release years and decades, identifies the most represented release decade, and contrasts absolute and relative genre growth between the 2000s and 2010s.

![Catalog Trends](Final%20Catalog%20Trends.png)

### Data Model

The title-level table serves as the primary reporting table. Separate title–genre and title–country tables allow multi-value metadata to be analyzed without inflating the overall catalog count. The genre-growth table contains pre-aggregated release-decade comparisons and is kept separate from the title-level relationships.

![Power BI Data Model](Data%20Model.png)

## 7. Key Findings

| Finding | Analytical interpretation |
|---|---|
| Movies account for 69.62% of all titles. | Movies constitute the majority of titles in this historical snapshot. |
| 5,927 titles (67.30%) were released in the 2010s, including 4,184 movies and 1,743 TV shows. | The 2010s are the most represented release decade in the dataset. |
| International Movies increased from 286 titles released in the 2000s to 1,923 in the 2010s. | This genre had the largest absolute increase across the two release cohorts: 1,637 titles. |
| TV Horror increased from 1 to 47 titles (+4,600%). | The largest relative increase illustrates why percentage growth should be interpreted alongside baseline counts. |
| Comedies increased from 266 to 1,053 titles, while their share fell from 32.84% to 17.77%. | Counts can increase while relative representation declines; the change in share was −15.07 percentage points. |
| Average movie runtime is 99.56 minutes; 50.43% of movies fall in the 90–119 minute range. | The largest runtime category is approximately 1.5 to 2 hours. |
| Average TV show season count is 1.76; 67.00% of TV shows have one recorded season. | Single-season titles dominate the recorded TV show inventory. |
| 4,009 titles (45.52%) are rated TV-MA, R or NC-17. | Mature-rated content represents nearly half the catalog under the project's analytical definition. |

## 8. Analytical Limitations

- This is a historical catalog snapshot, not a live inventory of Netflix offerings.
- Original release year is distinct from the date a title was added to Netflix. Comparisons between release decades describe the representation of those cohorts in the dataset, not historical subscriber growth or actual catalog size at those dates.
- The latest year may be incomplete, and small comparison baselines can produce unusually large growth percentages.
- Multiple genre, country and personnel assignments mean that related category counts can exceed the number of unique titles.
- Missing metadata may influence geographic and personnel rankings.
- Mature content is defined here as TV-MA, R or NC-17, rather than a universal age-rating standard.
- Recorded runtime and season values were checked for valid numeric conversion, not independently verified against the original productions.
- The dataset does not include audience viewing, subscriber, revenue or profitability measures. Findings reflect catalog composition and cannot establish popularity, demand or business performance.

## 9. Repository Contents

| File | Description |
|---|---|
| [Netflix_Queries.sql](Netflix_Queries.sql) | SQL analysis, cleaned views and data quality validation |
| [Netflix_Power_Bi_Project.pbix](Netflix_Power_Bi_Project.pbix) | Interactive three-page Power BI report |
| [Final Executive Overview.png](Final%20Executive%20Overview.png) | Executive overview screenshot |
| [Final Content Analysis.png](Final%20Content%20Analysis.png) | Content analysis screenshot |
| [Final Catalog Trends.png](Final%20Catalog%20Trends.png) | Catalog trends screenshot |
| [Data Model.png](Data%20Model.png) | Power BI model relationships |

## 10. Reproduce the Analysis

1. Obtain the original Netflix catalog CSV dataset used for this project.
2. In SQL Server, create a database named `Netflix_Titles`.
3. Import the CSV into `dbo.Netflix_Titles`, retaining the original column names. Store `release_year` as an integer and retain appropriate text types for the metadata fields, including `date_added`, `rating` and `duration`.
4. Open `Netflix_Queries.sql` in SSMS and execute the full script against the imported database using a SQL Server version and database compatibility level that support the SQL functions used.
5. Review the final validation results and compare them with the data quality checks documented above.
6. Open `Netflix_Power_Bi_Project.pbix` in Power BI Desktop. Update its SQL Server connection and credentials to match your environment, then refresh the report.
7. Explore the report pages, slicers and visual interactions.

The screenshots provide a static preview for readers who do not have SQL Server or Power BI Desktop installed.

---

*Independent analytics portfolio project for educational and professional demonstration purposes. This project is not affiliated with or endorsed by Netflix.*
