/*
PROJECT: Netflix Catalog Analysis

TOOLS:
SQL Server Management Studio
Microsoft Power BI

PROJECT OBJECTIVES:
- Analyze Netflix catalog composition.
- Identify content distribution and historical trends.
- Evaluate genres, countries, directors and cast members.
- Analyze movie durations and TV show season counts.
- Identify and document data quality limitations.

DATASET:
8,807 unique titles
6,131 Movies
2,676 TV Shows

LIMITATIONS:
This dataset represents a historical catalog snapshot,
not the current Netflix catalog.
The dataset does not contain viewership, revenue,
subscriber engagement or profitability metrics.
*/

--If Database is set to Master
SELECT DB_NAME() AS current_database;
Use Netflix_Titles;
GO

-- Create Cleaned Netflix Catalog View
-- Corrects misplaced movie durations in the rating field.
-- Preserves original source columns.
-- Creates rating_fix and duration_fix for analysis.
-- No original title records are deleted.
Go
create or alter view dbo.Netflix_Titles_cleaned as select *, case when rating like '%min%' and duration is null then null else rating end as rating_fix, case when rating like '%min%' and duration is NULL then rating else duration end as duration_fix
From Netflix_Titles;
GO

select * from Netflix_Titles 


--Null Country Count
SELECT COUNT(*) AS null_country_count
FROM Netflix_Titles
WHERE country IS NULL;


-- Individual Genre Extraction
-- Titles may belong to multiple genre categories.
-- Genre assignments are not mutually exclusive.
-- Total genre assignments may exceed total unique titles.
-- 42 distinct genres were identified.
-- 19,323 genre assignments across 8,807 titles.
SELECT
    show_id,
    title,
    TRIM(g.value) AS genre
FROM Netflix_Titles
CROSS APPLY STRING_SPLIT(CAST(listed_in AS VARCHAR(MAX)), ',') AS g
WHERE listed_in IS NOT NULL
  AND TRIM(g.value) <> ''
ORDER BY show_id;

 --Count of Genre DESC
SELECT
    TRIM(g.value) AS genre,
    COUNT(*) AS genre_count
FROM Netflix_Titles
CROSS APPLY STRING_SPLIT(CAST(listed_in AS VARCHAR(MAX)), ',') AS g
WHERE listed_in IS NOT NULL
  AND TRIM(g.value) <> ''
GROUP BY TRIM(g.value)
ORDER BY genre_count DESC;

GO

--Creates Netflix Titles Genre view
CREATE OR Alter VIEW dbo.Netflix_Title_Genres AS
SELECT
    show_id,
    title,
    TRIM(g.value) AS genre
FROM dbo.netflix_titles
CROSS APPLY STRING_SPLIT(
    CAST(listed_in AS VARCHAR(MAX)), ','
) AS g
WHERE listed_in IS NOT NULL
  AND TRIM(g.value) <> '';

  GO

--Genres view with individual genre assigments
  select *
  From dbo.Netflix_Title_Genres

  --Top 10 Countries by Catalog Title Count
SELECT TOP 10
    TRIM(c.value) AS country,
    COUNT(distinct show_id) AS netflix_title_count
FROM netflix_titles
CROSS APPLY STRING_SPLIT(
    CAST(country AS VARCHAR(MAX)), ','
) AS c
WHERE country IS NOT NULL and trim(c.value) <> ''
GROUP BY TRIM(c.value)
ORDER BY netflix_title_count DESC;

-- Content Type Distribution
-- Total catalog: 8,807 unique titles.
-- Movies: 6,131 (69.62%).
-- TV Shows: 2,676 (30.38%).
-- Movies represent the majority of the catalog.
select type, count(type) as type_count
From netflix_titles
Group by type
  

-- Annual Catalog Additions by Content Type
-- Uses date_added rather than release_year.
-- Titles without valid addition dates are excluded.
-- 98 titles have missing addition dates.
-- The final year may represent an incomplete year.
SELECT
    YEAR(TRY_CONVERT(DATE, CAST(date_added AS VARCHAR(MAX)))) AS year_added,
    CAST(type AS VARCHAR(50)) AS content_type,
    COUNT(distinct show_id) AS title_count
FROM netflix_titles
WHERE try_convert(date, cast(date_added as varchar(max))) is not null
GROUP BY
    YEAR(TRY_CONVERT(DATE, CAST(date_added AS VARCHAR(MAX)))),
    CAST(type AS VARCHAR(50))
ORDER BY year_added DESC, title_count DESC

-- Content Distribution by Original Release Year
-- Release year represents when the content was released,
-- not when it was added to Netflix.
-- All 8,807 titles contain a recorded release year.
select count(distinct show_id) as netflix_titles_count, release_year
From Netflix_Titles
Where release_year is not null
Group by release_year 
Order by release_year ASC;


SELECT
    show_id,
    title,
    TRIM(g.value) AS genre
FROM dbo.netflix_titles
CROSS APPLY STRING_SPLIT(
    CAST(listed_in AS VARCHAR(MAX)), ','
) AS g
WHERE listed_in IS NOT NULL
  AND TRIM(g.value) <> '';



--Genre and Release Year with the Highest Total Count
;With yearly_genre_count as (select release_year, count(distinct show_id) as title_count, trim(g.value) as genre
From Netflix_Titles
Cross Apply STRING_SPLIT(cast(listed_in as varchar(max)), ',') as g
Group by release_year, trim(g.value))

Select release_year, title_count, genre
From Yearly_genre_count
Where title_count = (select Max(title_count) from yearly_genre_count);

--Bottom 10 Genre-Year Combinations by Title Count
;With yearly_genre_count as (select release_year, count(distinct show_id) as title_count, trim(g.value) as genre
From Netflix_Titles
Cross Apply STRING_SPLIT(cast(listed_in as varchar(max)), ',') as g
Group by release_year, trim(g.value))

Select TOP 10 release_year, title_count, genre
From Yearly_genre_count
Order by title_count ASC, release_year

--Top 10 release years with highest title count
;With yearly_title_count as (select release_year, count(distinct show_id) as title_count
From Netflix_Titles
where release_year is not null
Group by release_year)

Select Top 10 title_count, release_year
From yearly_title_count
Order by title_count desc

--Bottom 10 Release Years with Lowest Title Count
;With yearly_title_count as (select release_year, count(distinct show_id) as title_count
From Netflix_Titles
where release_year is not null
Group by release_year)

Select Top 10 title_count, release_year
From yearly_title_count
Order by title_count ASC

--Years where Netflix had more Movies than Tv Shows
;With yearly_title_count as (select release_year, count(distinct show_id) as title_count, type
From Netflix_Titles
where release_year is not null
Group by release_year, type),

Type_count as (select release_year, sum(case when type = 'Movie' then title_count else 0 end) as movie_count, sum(case when type = 'tv show' then title_count else 0 end) as tv_show_count
from yearly_title_count
Group by release_year)

Select release_year, movie_count, tv_show_count
From Type_count
where movie_count > tv_show_count
Order by movie_count DESC

--Years where netflix had more tv shows than movies
--The years were 2021 and 1925
;With yearly_title_count as (select release_year, count(distinct show_id) as title_count, type
From Netflix_Titles
where release_year is not null
Group by release_year, type),

Type_count as (select release_year, sum(case when type = 'Movie' then title_count else 0 end) as movie_count, sum(case when type = 'tv show' then title_count else 0 end) as tv_show_count
from yearly_title_count
Group by release_year)

Select release_year, movie_count, tv_show_count
From Type_count
where tv_show_count > movie_count
Order by tv_show_count DESC

--Title Counts grouped by Decade and separated by Type
select (release_year/10) * 10 as decade, type, count(distinct show_id) as title_count
from Netflix_Titles
Group by type, (release_year/10)
Order by decade asc
;
-- Genre Analysis: 2000s v 2010s
-- 16 out of 42 genres decreased in representation between the 2000s and 2010s
-- 25 out of 42 genres increased in representation between the 2000s and 2010s
-- Documentaries increased in representation by 8.50 percentage points
-- Comedies decreased is represenatation by 15.07 percentage points
-- Absolute growth and relative representation
-- measure different aspects of catalog composition.

  ;WITH title_genres AS (
    SELECT
        n.show_id,
        n.title,
        (n.release_year / 10) * 10 AS decade,
        TRIM(g.value) AS genre
    FROM dbo.netflix_titles AS n
    CROSS APPLY STRING_SPLIT(
        CAST(n.listed_in AS VARCHAR(MAX)), ','
    ) AS g
    WHERE n.release_year IS NOT NULL
      AND n.listed_in IS NOT NULL
      AND TRIM(g.value) <> ''
),

genre_counts AS (
    SELECT
        decade,
        genre,
        COUNT(DISTINCT show_id) AS genre_title_count
    FROM title_genres
    GROUP BY decade, genre
),

decade_totals AS (
    SELECT
        (release_year / 10) * 10 AS decade,
        COUNT(DISTINCT show_id) AS total_titles
    FROM dbo.netflix_titles
    WHERE release_year IS NOT NULL
    GROUP BY (release_year / 10) * 10
),

genre_percentages as (Select gc.genre, gc.decade, gc.genre_title_count,
cast(gc.genre_title_count * 100.0/dt.total_titles
as decimal(5,2)
) as genre_percentage
From genre_counts as gc
Join decade_totals as dt
   on gc.decade = dt.decade
   Where gc.decade IN (2000, 2010)
)

   SELECT
    genre,

    coalesce(MAX(CASE
        WHEN decade = 2000
        THEN genre_percentage
    END), 0) as percentage_2000s,

    coalesce(MAX(CASE
        WHEN decade = 2010
        THEN genre_percentage
    END), 0) as percentage_2010s,

    coalesce(MAX(CASE
        WHEN decade = 2010
        THEN genre_percentage
    END), 0)
    -
    coalesce(MAX(CASE
        WHEN decade = 2000
        THEN genre_percentage
    END), 0) as percentage_point_change

FROM genre_percentages
GROUP BY genre
ORDER BY percentage_point_change desc

--Total title counts grouped by decade where genre is Comedy
--2000s had 266 and 2010s have 1053
 ;WITH title_genres AS (
    SELECT
        n.show_id,
        n.title,
        (n.release_year / 10) * 10 AS decade,
        TRIM(g.value) AS genre
    FROM dbo.netflix_titles AS n
    CROSS APPLY STRING_SPLIT(
        CAST(n.listed_in AS VARCHAR(MAX)), ','
    ) AS g
    WHERE n.release_year IS NOT NULL
      AND n.listed_in IS NOT NULL
      AND TRIM(g.value) <> ''
),

genre_counts AS (
    SELECT
        decade,
        genre,
        COUNT(DISTINCT show_id) AS genre_title_count
    FROM title_genres
    GROUP BY decade, genre
)

SELECT
    gc.genre,
    gc.genre_title_count,
    gc.decade
FROM genre_counts AS gc
WHERE gc.genre = 'Comedies'
  AND gc.decade IN (2000, 2010)
ORDER BY gc.decade;

--------------------------
GO

Create or Alter View dbo.Netflix_Genre_Growth as WITH title_genres AS (
    SELECT
        n.show_id,
        n.title,
        n.type,
        (n.release_year / 10) * 10 AS decade,
        TRIM(g.value) AS genre
    FROM dbo.netflix_titles AS n
    CROSS APPLY STRING_SPLIT(
        CAST(n.listed_in AS VARCHAR(MAX)), ','
    ) AS g
    WHERE n.release_year IS NOT NULL
      AND n.listed_in IS NOT NULL
      AND TRIM(g.value) <> ''
),
genre_counts AS (
    SELECT
        decade,
        genre,
        type,
        COUNT(DISTINCT show_id) AS genre_title_count
    FROM title_genres
    GROUP BY decade, genre, type
),
genre_growth as (select genre, type, sum(case when decade = 2000 then genre_title_count else 0 end) as count_2000s,
sum(case when decade = 2010 then genre_title_count else 0 end) as count_2010s
From genre_counts 
Where decade in (2000, 2010)
Group by genre, type)

select genre, type, count_2000s, count_2010s, (count_2010s - count_2000s) as title_increase, cast((count_2010s - count_2000s) * 100.0/Nullif(count_2000s, 0) as decimal(10,2)) as growth_percentage
From genre_growth;

Go

SELECT COUNT(*) AS total_rows
FROM dbo.Netflix_Genre_Growth;

SELECT *
FROM dbo.Netflix_Genre_Growth
ORDER BY growth_percentage DESC;



--Genre growth Analysis: 2000 v 2010s
--TV Horror(Tv Shows) had the highest growth rate at 4600% from 1 shows in the 2000s to 47 in the 2010s, a 46 title increase
--However International Movies experienced the largest TITLE INCREASE 286 in the 2000s to 1923 in the 2010s, a 1637 title increase





SELECT *
FROM dbo.Netflix_Genre_Growth
WHERE type = 'Movie'
ORDER BY growth_percentage DESC;

--Growth Percentage of TV Shows between the decades of 2000 and 2010s on Netflix
--TV Horror was the largest increase at 4600%, followed by Korean TV Shows at 4133.33%
SELECT *
FROM dbo.Netflix_Genre_Growth
WHERE type = 'TV Show'
ORDER BY growth_percentage DESC;
 



--Title Counts by decade seperated by Type
--The 2010s had the highest title counts for Movies(4184) and TV Shows (1743)
;with Decade_trends as (select type, count(Distinct show_id) as title_count, cast((release_year/10 * 10) as INT) as decade
From netflix_titles
Where release_year is not null
Group by cast((release_year/10) * 10 as int), type)

Select decade, type, title_count
from Decade_trends
Order by title_count DESC


---Movie and Tv Show counts by Decade
;with Decade_trends as (select type, count(Distinct show_id) as title_count, cast((release_year/10 * 10) as INT) as decade
From netflix_titles
Where release_year is not null
Group by cast((release_year/10) * 10 as int), type),

Decade_totals as (select decade, sum(title_count) as decade_total
From Decade_trends
Group by decade)

Select dto.decade, dt.type, dt.title_count, dto.decade_total, Cast(Round((dt.title_count * 100.0/dto.decade_total), 2) as decimal(10,2)) as type_percentage
from Decade_totals as dto
inner join Decade_trends as dt
    on dto.decade = dt.decade
Order by decade_total DESC

--Count of Null release years
--All 8,807 Netflix Titles in the data set have a 
--recorded release year. No missing release years were found
Select count(distinct show_id) as title_count
From Netflix_Titles
where release_year is null
  

--The year for the highest negative growth for Movies rate was 2012 at -76.92%, the year with the highest growth rate for Movies was 2011 at 1200% at 12 new movies
--The year for the highest negative growth rate for TV Shows was 2021 at -14.98%, the year with the highest growth rate was 2016 at 870.59%
;with yearly_additions as ( select year(try_convert(date, cast(date_added as varchar(Max)))) as year_added,
cast(type as varchar(50)) as content_type,
Count(DISTINCT show_id) as title_count
From Netflix_Titles
WHERE TRY_CONVERT(
    DATE, CAST(date_added AS VARCHAR(MAX))
) IS NOT NULL
Group by year(try_convert(date, cast(date_added as varchar(Max)))),
Cast(type as varchar(50))
),

yearly_comparison as (select year_added, content_type, title_count, lag(title_count) over (partition by content_type order by year_added) as previous_year_count, lag(year_added) over (partition by content_type order by year_added) as previous_year
From yearly_additions
),

growth_calcs as ( SELECT
    year_added,
    content_type,
    title_count,
    previous_year_count,
    title_count - previous_year_count AS title_change,
    CAST(
        (title_count - previous_year_count) * 100.0
        / NULLIF(previous_year_count, 0)
        AS DECIMAL(10,2)
    ) AS growth_percentage
FROM yearly_comparison
WHERE content_type IN ('Movie', 'TV Show') and year_added = (previous_year + 1))

--Maximum Movie growth exceeded maximum TV Show growth by 329.41 percentage points
select content_type, Max(growth_percentage) as maximum_growth_percentage
From growth_calcs
Group by content_type;



--The year for the highest negative growth for Movies rate was 2012 at -76.92%, the year with the highest growth rate for Movies was 2011 at 1200% at 12 new movies
--The year for the highest negative growth rate for TV Shows was 2021 at -14.98%, the year with the highest growth rate was 2016 at 870.59%
--Peak annual Movie additions exceeded peak TV Show additions by 830 titles
;with yearly_additions as ( select year(try_convert(date, cast(date_added as varchar(Max)))) as year_added,
cast(type as varchar(50)) as content_type,
Count(DISTINCT show_id) as title_count
From Netflix_Titles
WHERE TRY_CONVERT(
    DATE, CAST(date_added AS VARCHAR(MAX))
) IS NOT NULL
Group by year(try_convert(date, cast(date_added as varchar(Max)))),
Cast(type as varchar(50))
)

select content_type, (Max(title_count)) as max_title_count
From yearly_additions
Group by content_type

--The year for the highest negative growth for Movies rate was 2012 at -76.92%, the year with the highest growth rate for Movies was 2011 at 1200% at 12 new movies
--The year for the highest negative growth rate for TV Shows was 2021 at -14.98%, the year with the highest growth rate was 2016 at 870.59%

;with yearly_additions as ( select year(try_convert(date, cast(date_added as varchar(Max)))) as year_added,
cast(type as varchar(50)) as content_type,
Count(DISTINCT show_id) as title_count
From Netflix_Titles
WHERE TRY_CONVERT(
    DATE, CAST(date_added AS VARCHAR(MAX))
) IS NOT NULL
Group by year(try_convert(date, cast(date_added as varchar(Max)))),
Cast(type as varchar(50))
),

yearly_comparison as (select year_added, content_type, title_count, lag(title_count) over (partition by content_type order by year_added) as previous_year_count, lag(year_added) over (partition by content_type order by year_added) as previous_year
From yearly_additions
),

growth_calcs as ( SELECT
    year_added,
    content_type,
    title_count,
    previous_year_count,
    previous_year,
    title_count - previous_year_count AS title_change,
    CAST(
        (title_count - previous_year_count) * 100.0
        / NULLIF(previous_year_count, 0)
        AS DECIMAL(10,2)
    ) AS growth_percentage
FROM yearly_comparison
WHERE content_type IN ('Movie', 'TV Show') and year_added = (previous_year + 1))

SELECT
    content_type,
    COUNT(distinct year_added) AS total_years,
    SUM(CASE
        WHEN growth_percentage > 0 THEN 1
        ELSE 0
    END) AS growth_years,

    SUM(CASE
        WHEN growth_percentage < 0 THEN 1
        ELSE 0
    END) AS decline_years,

    SUM(CASE
        WHEN growth_percentage = 0 THEN 1
        ELSE 0
    END) AS no_change_years,

    CAST(
        SUM(CASE
            WHEN growth_percentage > 0 THEN 1.0
            ELSE 0
        END) * 100.0 / COUNT(distinct year_added)
        AS DECIMAL(5,2)
    ) AS growth_consistency_percentage

FROM growth_calcs
WHERE year_added BETWEEN 2014 AND 2021
  AND growth_percentage IS NOT NULL
GROUP BY content_type;

--Comparison of each year against the prior year
--Movies experienced their highest growth percentage at 1200% in 2011
--Movies experienced their lowest growth percentage at -76.92% in 2012
--TV Shows experienced their highest growth percentage at 870.59% in 2016
--TV Shows experienced their lowest growth percentage at -14.98% in 2021
;with yearly_additions as ( select year(try_convert(date, cast(date_added as varchar(Max)))) as year_added,
cast(type as varchar(50)) as content_type,
Count(DISTINCT show_id) as title_count
From Netflix_Titles
Where try_convert(date, cast(date_added as varchar(max))) is not null
Group by year(try_convert(date, cast(date_added as varchar(Max)))),
Cast(type as varchar(50))
),

yearly_comparison as (select year_added, content_type, title_count, lag(title_count) over (partition by content_type order by year_added) as previous_year_count, lag(year_added) over (partition by content_type order by year_added) as previous_year
From yearly_additions
),

growth_calcs as ( SELECT
    year_added,
    content_type,
    title_count,
    previous_year_count,
    title_count - previous_year_count AS title_change,
    CAST(
        (title_count - previous_year_count) * 100.0
        / NULLIF(previous_year_count, 0)
        AS DECIMAL(10,2)
    ) AS growth_percentage
FROM yearly_comparison
WHERE content_type IN ('Movie', 'TV Show') and year_added = (previous_year + 1)),

ranked_growth as (select year_added, content_type, title_count, previous_year_count, title_change, growth_percentage, ROW_NUMBER() over (partition by content_type order by growth_percentage DESC) as highest_percentage_ranking, ROW_NUMBER() over (partition by content_type order by growth_percentage asc) as lowest_percentage_ranking
From growth_calcs
where growth_percentage is not null)

select content_type, year_added, title_count, previous_year_count, title_change, growth_percentage as growth_percentage_numeric, concat(growth_percentage, '%') as growth_percentage_display, highest_percentage_ranking, lowest_percentage_ranking
From ranked_growth
where highest_percentage_ranking = 1 or lowest_percentage_ranking = 1
Order by growth_percentage_numeric DESC;

--Year with highest movie and tv show additions
;with yearly_additions as ( select year(try_convert(date, cast(date_added as varchar(Max)))) as year_added,
cast(type as varchar(50)) as content_type,
Count(DISTINCT show_id) as title_count
From Netflix_Titles
WHERE TRY_CONVERT(DATE, CAST(date_added AS VARCHAR(MAX))) IS NOT NULL
Group by year(try_convert(date, cast(date_added as varchar(Max)))),
Cast(type as varchar(50))
),

rank_additions as (select year_added, content_type, title_count, row_number() over(partition by content_type order by title_count desc) as content_partition
From yearly_additions)

select content_type, sum(title_count) as total_titles, Max(title_count) as highest_yearly_title_count, Cast(avg(cast(title_count as decimal(10,2))) as decimal(10,2)) as average_title_count, max(case when content_partition = 1 then year_added end) as highest_year
From rank_additions
Group by content_type

-- Country Representation as a Percentage of All Titles
-- Titles may be associated with multiple countries.
-- Country percentages are not mutually exclusive
-- and may collectively exceed 100%.
-- 831 titles are missing country information.
-- Blank country assignments are excluded.
;WITH country_title_counts AS (
    SELECT
        COUNT(DISTINCT show_id) AS show_id_count,
        TRIM(value) AS country,
        count(distinct show_id) as distinct_show_id_count
    FROM netflix_titles
    CROSS APPLY STRING_SPLIT(
        CAST(country AS VARCHAR(MAX)), ','
    )
    WHERE country IS NOT NULL
      AND TRIM(value) <> ''
    GROUP BY TRIM(value)
)


Select country, show_id_count, show_id_count * 100.0 /
(SELECT COUNT(DISTINCT show_id) FROM netflix_titles) as country_percentage
From country_title_counts
Order by country_percentage desc

--Title count and percentage of Movies and TV Shows by Country
;with US_International_count as (select type, count(distinct show_id) as show_id_count,
case when country like '%United States%' then 'US Content'
     when country is null or trim(cast(country as varchar(Max))) = '' then 'Unknown'
     else 'International Content'
End as content_classification
From Netflix_Titles
Group by type, case when country like '%United States%' then 'US Content'
     when country is null or trim(cast(country as varchar(Max))) = '' then 'Unknown'
     else 'International Content' END)

select show_id_count, type, content_classification, Cast(Round(show_id_count * 100.0/(select count(distinct show_id) from Netflix_Titles), 2) as decimal(10,2)) as content_percentage
From US_International_count


--U.S. vs. International Netflix Content by Type
;with US_International_count as (select type, count(distinct show_id) as show_id_count,
case when country like '%United States%' then 'US Content'
     when country is null or trim(cast(country as varchar(Max))) = '' then 'Unknown'
     else 'International Content'
End as content_classification
From Netflix_Titles
Group by type, case when country like '%United States%' then 'US Content'
     when country is null or trim(cast(country as varchar(Max))) = '' then 'Unknown'
     else 'International Content' END)

select show_id_count, type, content_classification, Cast(Round(show_id_count * 100.0/((SELECT COUNT(DISTINCT show_id)
 FROM Netflix_Titles
 WHERE type = US_International_count.type)), 2) as decimal(10,2)) as content_percentage
From US_International_count;

-- Director Analysis
-- 2,634 titles (29.91%) lack director information.
-- Director rankings use available director credits.
-- Titles may have multiple directors.
-- Missing credits may influence rankings.
select TOP 10 count(distinct show_id) as show_id_count, trim(g.value) as director
From netflix_titles
CROSS APply string_split(cast (director as varchar(max)), ',') as g
Where director is not null and trim(g.value) <> ''
Group by trim(g.value)
Order by show_id_count DESC

--Director Analysis of Tv Shows
select TOP 15 trim(g.value) as  director, count(distinct show_id) as show_id_count, cast(type as varchar(max)) as type
From netflix_titles
Cross Apply string_split(cast(director as varchar(max)), ',') as g
Where director is not null and trim(g.value) <> '' and cast(type as varchar(max)) = 'Tv Show'
Group by trim(g.value), cast(type as varchar(max))
Order by show_id_count DESC

--
;with director_counts as (select trim(g.value) as director,
cast(type as varchar(max)) as type, 
count(distinct show_id) as title_count
From Netflix_Titles
Cross apply string_split(cast(director as varchar(max)), ',') as g
where director is not null and trim(g.value) <> ''
Group by trim(g.value), cast(type as varchar(max))
)

select type, cast(avg(cast(title_count as decimal(10, 2))) as decimal(10,2)) as average_titles_per_director
From director_counts
Group by type

--Count of Titles by director for tv show and movies
;with director_counts as (select Trim(s.value) as director,
cast(type as varchar(max)) as type, 
count(distinct show_id) as title_count
From Netflix_Titles
CROSS APPLY string_split(cast(director as varchar(max)), ',') as s
where director is not null and trim(S.value) <> ''
Group by Trim(s.value), cast(type as varchar(max))
)

select TOP 10 director, type, title_count
From director_counts
Where type = 'TV Show'
Order by title_count DESC

;with director_counts as (select trim(s.value) as director,
cast(type as varchar(max)) as type, 
count(distinct show_id) as title_count
From Netflix_Titles
CROSS APPLY string_split(cast(director as varchar(max)), ',') as s 
where director is not null and trim(s.value) <> ''
Group by Trim(s.value), cast(type as varchar(max))
)

select TOP 10 director, type, title_count
From director_counts
Where type = 'Movie'
Order by title_count DESC

--Top 5 TV Show Directors
;with director_counts as (select count(distinct show_id) as distinct_show_id_count, type, trim(g.value) as director
from Netflix_Titles
cross apply string_split(cast(director as varchar(max)), ',') as g
where director is not null and trim(g.value) <> ''
Group by trim(g.value), type),

director_rankings as (select distinct_show_id_count, type, director, row_number() over (partition by type order by distinct_show_id_count desc, director asc) as director_ranking
from director_counts),

director_release_year_type as (select count(distinct show_id) as distinct_show_id_count, trim(g.value) as director, release_year, type
from netflix_titles
cross apply string_split(cast(director as varchar(max)), ',') as g
where release_year is not null and director is not null and trim(g.value) <> ''
Group by trim(g.value), release_year, type
)

Select dryt.distinct_show_id_count, dr.director_ranking, dr.type, dr.director, dryt.release_year
from director_release_year_type as dryt
INNER JOIN director_rankings as dr
    ON dryt.director = dr.director and dryt.type = dr.type
where dr.type = 'Tv Show' and director_ranking <= 5
order by dr.director_ranking asc, dryt.release_year ASC;

--Top 5 Movie Directors
--2018 had the highest combined count, with 33 director-title assocations
--Jan Suter and Raul Campos each had 12 titles associated with 2018
--35.48% of the 93 director-title assocations occured in 2018
;with director_counts as (select count(distinct show_id) as distinct_show_id_count, type, trim(g.value) as director
from Netflix_Titles
cross apply string_split(cast(director as varchar(max)), ',') as g
where director is not null and trim(g.value) <> ''
Group by trim(g.value), type),

director_rankings as (select distinct_show_id_count, type, director, row_number() over (partition by type order by distinct_show_id_count desc, director asc) as director_ranking
from director_counts),

director_release_year_type as (select count(distinct show_id) as distinct_show_id_count, trim(g.value) as director, release_year, type
from netflix_titles
cross apply string_split(cast(director as varchar(max)), ',') as g
where release_year is not null and director is not null and trim(g.value) <> ''
Group by trim(g.value), release_year, type
)

Select dryt.distinct_show_id_count, dr.director_ranking, dr.type, dr.director, dryt.release_year
from director_release_year_type as dryt
INNER JOIN director_rankings as dr
    ON dryt.director = dr.director and dryt.type = dr.type
where dr.type = 'Movie' and director_ranking <= 5
order by dr.director_ranking asc, dryt.release_year ASC;

--The 10 selected directors were collectively associated with 89 unique Netflix titles, 
--representing approximately 1.01% of the 8,807-title catalog. 
--This indicates relatively low catalog concentration among these selected directors.
select count(distinct show_id) as show_id_count, cast((count(distinct show_id) * 100.0)/(select count(distinct show_id) from netflix_titles) as decimal(10,2)) as director_percentage
From Netflix_Titles
Cross Apply string_split(cast(director as varchar(max)), ',') as s
Where trim(s.value) IN ('Rajiv Chilaka', 'Jan Suter', 'Raúl Campos', 'Suhas Kadav', 'Jay Karas', 'Alastair Fothergill', 'Ken Burns', 'Gautham Vasudev Menon', 'Hsu Fu-chun', 'Iginio Straffi')

--
;with Top_10_Director_Info as (select trim(s.value) as director, count(distinct show_id) as director_title_count, cast(type as varchar(max)) as type
From Netflix_Titles
Cross Apply string_split(cast(director as varchar(max)), ',') as s
where director is not null and trim(s.value) <> ''
Group by trim(s.value), cast(type as varchar(max))
)


Select Top 10 director, director_title_count, type, cast((director_title_count * 100.0)/(select count(distinct show_id) from netflix_titles where type = 'Tv Show') as decimal(10,2)) as director_percentage
From Top_10_Director_Info
Where type = 'TV SHOW'
Order by director_title_count DESC, director ASC;

--
;with Top_10_Director_Info as (select trim(s.value) as director, count(distinct show_id) as director_title_count, cast(type as varchar(max)) as type
From Netflix_Titles
Cross Apply string_split(cast(director as varchar(max)), ',') as s
where director is not null and trim(s.value) <> ''
Group by trim(s.value), cast(type as varchar(max))
)


Select Top 10 director, director_title_count, type, cast((director_title_count * 100.0)/(select count(distinct show_id) from netflix_titles where type = 'Movie') as decimal(10,2)) as director_percentage
From Top_10_Director_Info
Where type = 'Movie'
Order by director_title_count desc, director asc;

--Rating Analysis
--The largest rating is TV-MA at 36.41% at 3207 titles, the 2nd highest is TV-14 at 24.53% at 2160
;with rating_calc as (select count(distinct show_id) as title_count, rating_fix, cast((count(distinct show_id) * 100.0/(select count(distinct show_id) from Netflix_Titles)) as decimal(10,2)) as rating_percentage
from dbo.netflix_titles_cleaned
Group by rating_fix)

select title_count, rating_fix, rating_percentage
From rating_calc
Order by rating_percentage DESC

--Rating Distribution by Type
Select type, rating_fix, count(distinct show_id) as title_count
From dbo.netflix_titles_cleaned
Group by type, rating_fix
Order by title_count DESC, type DESC

--Rating Percentage based on Type and Rating
--The largest rating percentage for Movies is TV-MA at 33.63%, it consists of 2062 titles out of 6131 total titles for Movies
--The largest rating percentage for Tv Shows is TV-MA at 42.79%, it consists of 1145 out of a total of 2676 total titles for TV Shows
--DISCOVERY Data Quality Issue: There is Duration data in our rating columns
;with type_and_rating as (select count(distinct show_id) as title_count, type, rating_fix
From dbo.netflix_titles_cleaned
Group by type, rating_fix),

Distinct_Title_Count as (select sum(title_count) as title_sum, type
From type_and_rating
Group by type)

Select tr.title_count, tr.type, tr.rating_fix, dt.title_sum, cast((tr.title_count * 100.0/dt.title_sum) as decimal(10,2)) as rating_percentage
From type_and_rating as tr
INNER JOIN Distinct_Title_Count as dt
   on tr.type = dt.type
Order by tr.type, rating_percentage desc

--Finding where duration and rating is NULL and fixing the data
Select show_id, title, type, rating, duration, release_year
From dbo.Netflix_Titles
where rating is null or rating like '%min%'

select case when rating like '%min%' and duration is null then null else rating end as rating_fix,
case when rating like '%min%' and duration is NULL then rating else duration end as duration_fix
From dbo.netflix_titles

--Areas where duration and rating fix is null
select show_id, rating, duration, case when rating like '%min%' and duration is null then null else rating end as rating_fix,
case when rating like '%min%' and duration is NULL then rating else duration end as duration_fix
From Netflix_Titles
where rating like '%min%' and duration is NULL


--Count of missing ratings, missing durations, and invalid ratings
--Ratings has a count of 7 missing values, duration and invalid ratings have 0
select count(*) as total_rows, count(distinct show_id) as distinct_title_count, sum(case when rating_fix is null then 1 else 0 end) as missing_ratings, sum(case when duration_fix is null then 1 else 0 end) as missing_durations, sum(case when rating_fix like '%min%' then 1 else 0 end) as invalid_ratings
From Netflix_Titles_cleaned

-- Mature Content Rating Distribution
-- Mature content is defined for this analysis as
-- titles rated TV-MA, R or NC-17.
-- Percentages are calculated within each content type.
-- This classification is an analytical definition.
Select type, count(distinct show_id) as total_titles, Sum(case when rating_fix in ('TV-MA', 'R', 'NC-17') then 1 else 0 end) as rating_total, cast(sum(case when rating_fix in ('TV-MA', 'R', 'NC-17') then 1 else 0 end) * 100.0/count(distinct show_id) as decimal(10,2)) as mature_rating_percentage
from netflix_titles_cleaned
Group by type

--Movie duration analysis
--Average movie time is ~100 mins
--Minimum duration is 3 minutes and maximum duration is 312 minutes
;with duration_in_minutes as (select show_id, title, type, duration_fix, Try_cast(replace(duration_fix, ' min', '') as INT) as duration_minutes
From Netflix_Titles_cleaned
where type = 'Movie')

select count(distinct show_id) as distinct_movie_count, cast(avg(cast(duration_minutes as decimal(10,2))) as decimal(10,2)) as average_duration_minutes, min(duration_minutes) as lowest_duration_minutes, max(duration_minutes) as highest_duration_minutes, sum(case when duration_minutes is null then 1 else 0 end) as invalid_durations
From duration_in_minutes

--Minimum Movie Duration Investigation
--Silent(2014) has a runtime of 3 mins
--It is a short film by directors Limbert Fabian and Brandon Oldenburg
--Short duration retained; runtime accuracy has not been independently verified
;with duration_in_minutes as (select show_id, title, type, duration_fix, Try_cast(replace(duration_fix, ' min', '') as INT) as duration_minutes, release_year, listed_in, description
From Netflix_Titles_cleaned
where type = 'Movie')

Select show_id, title, duration_fix, duration_minutes, release_year, listed_in, description
From duration_in_minutes
Where duration_minutes <= 3

--Maximum Movie Duration Investigation
--Black Mirror:Bandersnatch(2018) has a runtime of 312 minutes
--It is an interactive movie directed by David Slade
--Viewers make decisions that influence the storyline and ending
--Recorded duration retained; exact runtime has not been independently verified
;with duration_in_minutes as (select show_id, title, type, duration_fix, Try_cast(replace(duration_fix, ' min', '') as INT) as duration_minutes, release_year, listed_in, description
From Netflix_Titles_cleaned
where type = 'Movie')

select show_id, title, duration_fix, duration_minutes, release_year, listed_in, description
from duration_in_minutes
where duration_minutes = 312

--Top 10 Longest Movies
--6 out of the 10 longest movies were released before the year 1990
--All 10 movies exceed 3.5 hours in duration
--Two titles are interactive movies, which may contribute to their unusual recorded durations
--An Interactive Movie is a type of movie where you actively participate in the choices that the main character makes
;with duration_in_minutes as (select show_id, title, type, duration_fix, Try_cast(replace(duration_fix, ' min', '') as INT) as duration_minutes, release_year, listed_in, description
From Netflix_Titles_cleaned
where type = 'Movie'),

duration_ranking as (select show_id, title, duration_minutes, release_year, row_number() over (order by duration_minutes desc, show_id) as duration_ranking_tier
From duration_in_minutes)

select show_id, title, duration_minutes, release_year, duration_ranking_tier
From duration_ranking
where duration_ranking_tier <= 10
Order by duration_ranking_tier ASC

--Top 10 Shortest Movies
--4 out of the 10 Shortest movies have runetimes under 10 minutes long
--All 10 movies were released in 2014 and later
--Runtimes among the 10 shortest movies range from 3 to 12 minutes
--'Besieged Bread'(2015) ranks the 10th with a runtime of 12 minutes
--'Silent'(2014) ranks first with a runtime of 3 minutes
;with duration_in_minutes as (select show_id, title, type, duration_fix, Try_cast(replace(duration_fix, ' min', '') as INT) as duration_minutes, release_year, listed_in, description
From Netflix_Titles_cleaned
where type = 'Movie'),

duration_ranking as (select show_id, title, duration_minutes, release_year, row_number() over (order by duration_minutes asc, show_id) as duration_ranking_tier
From duration_in_minutes)

Select show_id, title, duration_minutes, release_year, duration_ranking_tier
From duration_ranking
Where duration_ranking_tier <= 10
order by duration_ranking_tier ASC

--Movie Count seperated by duration in minutes category
--The largest category is 90-119 mintues, containing 3092 movies(50.43%)
;with duration_in_minutes as (select show_id, title, type, duration_fix, Try_cast(replace(duration_fix, ' min', '') as INT) as duration_minutes, release_year, listed_in, description
From Netflix_Titles_cleaned
where type = 'Movie'),

duration_case_rankings as (select show_id, duration_minutes, case when duration_minutes < 30 then '0-29 minutes' when duration_minutes between 30 and 59 then '30-59 minutes' when duration_minutes between 60 and 89 then '60-89 minutes' when duration_minutes between 90 and 119 then '90-119 minutes' when duration_minutes between 120 and 149 then '120-149 minutes' when duration_minutes between 150 and 179 then '150-179 minutes' when duration_minutes >= 180 then '180 and above minutes' end as duration_in_minutes_category
From duration_in_minutes)

select duration_in_minutes_category, count(distinct show_id) as movie_count, (select count(distinct show_id) from duration_in_minutes) as total_movies, cast(count(distinct show_id) * 100.0/(select count(distinct show_id) from duration_in_minutes) as decimal(10,2)) as duration_in_minutes_percentage
from duration_case_rankings
Group by duration_in_minutes_category
Order by movie_count DESC

--Duration Analysis by decade
--The 1960s have the highest average runtime at 147.61 minutes
--The 1940s have the lowest average runtime at 51.38 minutes
--The 2010s contain both the shortest and longest movies
--The 2020s are only partially represent in this dataset
;with duration_in_minutes as (select show_id, title, type, duration_fix, Try_cast(replace(duration_fix, ' min', '') as INT) as duration_minutes, release_year, listed_in, description
From Netflix_Titles_cleaned
where type = 'Movie')

Select (release_year/10) * 10 as decade, count(distinct show_id) as movie_count, cast(avg(cast(duration_minutes as decimal(10,2))) as decimal(10,2)) as average_duration_minutes, min(duration_minutes) as shortest_duration_minutes, max(duration_minutes) as longest_duration_minutes
from duration_in_minutes
Group by (release_year/10)
Order by decade asc;

--Average Movie Duration by Genre
--Classic Movies average 19 minutes longer than the overall movie average
--Internation Movies have the largest title count out of all the movies
;with duration_in_minutes as (select show_id, title, type, duration_fix, Try_cast(replace(duration_fix, ' min', '') as INT) as duration_minutes, release_year, TRIM(g.value) AS genre, description
From Netflix_Titles_cleaned
Cross Apply string_split(CAST(listed_in AS VARCHAR(MAX)), ',') AS g
where type = 'Movie' and trim(g.value) <> '')

Select genre, count(distinct show_id) as movie_count, cast(avg(cast(duration_minutes as decimal(10,2))) as decimal(10,2)) as average_duration_minutes, min(duration_minutes) as shortest_duration_minutes, max(duration_minutes) as longest_duration_minutes
From duration_in_minutes
Group by genre
order by average_duration_minutes asc

--Average Movie Duration where Genre is Movies
--Total of 57 titles in this category
--41 of these titles are under 60 minutes at 71.93%
;with duration_in_minutes as (select show_id, title, type, duration_fix, Try_cast(replace(duration_fix, ' min', '') as INT) as duration_minutes, release_year, TRIM(g.value) AS genre, description, country
From Netflix_Titles_cleaned
Cross Apply string_split(CAST(listed_in AS VARCHAR(MAX)), ',') AS g
where type = 'Movie' and trim(g.value) <> '')

Select genre, count(distinct show_id) as total_movies, sum(case when duration_minutes < 60 then 1 else 0 end) as movies_under_60, cast(sum(case when duration_minutes < 60 then 1 else 0 end) * 100.0/count(distinct show_id) as decimal(10,2)) as under_60_percentage
From duration_in_minutes
Where genre = 'Movies'
Group by genre


--Missing Country Percentage where genre is Movies
--40.35% of these movies have a null country
--Total Movie Count where genre is Movies is 57 titles 
;with duration_in_minutes as (select show_id, title, type, duration_fix, Try_cast(replace(duration_fix, ' min', '') as INT) as duration_minutes, release_year, TRIM(g.value) AS genre, description, country
From Netflix_Titles_cleaned
Cross Apply string_split(CAST(listed_in AS VARCHAR(MAX)), ',') AS g
where type = 'Movie' and trim(g.value) <> '')

select genre, count(distinct show_id) as total_movies, sum(case when country is null then 1 else 0 end) as null_country_count, cast(sum(case when country is null then 1 else 0 end) * 100.0/count(distinct show_id) as decimal(10,2)) as null_country_percentage
From duration_in_Minutes
where genre = 'Movies'
Group by genre;

--Season Count
--17 shows out of 2676 shows have a season count of 10 and above seasons
--1793 out of 2676 have only 1 season
--The show with the highest amount of season is Grey's Anatomy at 17 seasons total
Select show_id, title, type, duration_fix, try_cast(replace(replace(duration_fix, ' Seasons', ''), ' Season', '') as int)  as season_count
From Netflix_Titles_cleaned
Where type = 'Tv Show'
Order by season_count desc

--Season Statistics
--Average TV Show has 1.76 seasons
--The lowest season count is 1
--The highest season count is 17
;with tv_show_seasons as (Select show_id, title, type, duration_fix, try_cast(replace(replace(duration_fix, ' Seasons', ''), ' Season', '') as int)  as season_count
From Netflix_Titles_cleaned
Where type = 'Tv Show')

Select count(distinct show_id) as total_tv_shows, cast(avg(cast(season_count as decimal(10,2))) as decimal(10,2)) as season_count_average, min(season_count) as minimum_season_count, max(season_count) as maximum_season_count, sum(case when season_count is null then 1 else 0 end) as invalid_season_counts
From tv_show_seasons;

--Top 10 TV Shows by Season Count
--The show with the highest season count is  Grey's Anatomy, followed by NCIS and Supernatural both with 15 seasons each
--8 out of the top TV Shows have recorded relesae years between 2015 and 2020
--6 of the top 10 shows contained at least 13 seasons
--These Top 10 Tv Shows make up 0.37% of Netflix's TV Show entire catalog
;with tv_show_seasons as (Select show_id, title, type, duration_fix, try_cast(replace(replace(duration_fix, ' Seasons', ''), ' Season', '') as int)  as season_count, release_year
From Netflix_Titles_cleaned
Where type = 'Tv Show'),

tv_show_rankings as (select show_id, title, type, duration_fix, season_count, row_number() over (order by season_count desc, show_id desc) as season_count_ranking, release_year
From tv_show_seasons)

select show_id, title, type, season_count, season_count_ranking, release_year
from tv_show_rankings
where season_count_ranking <= 10
Order by season_count_ranking ASC

--TV Shows by Category
--67% of all TV Shows only contain 1 Season
--90.32% of all TV Shows contain 3 Seasons or Fewer, representing 2,417 TV Shows
--Only 3.70% of all TV Shows contain 6 or more Seasons
--Only 0.64% of all TV Shows contatin 10 or more Seasons, representing 17 Tv Shows
;with tv_show_seasons as (Select show_id, title, type, duration_fix, try_cast(replace(replace(duration_fix, ' Seasons', ''), ' Season', '') as int)  as season_count, release_year
From Netflix_Titles_cleaned
Where type = 'Tv Show'),

Season_category_Groups as (select  show_id, case when season_count = 1 then '1 Season' when season_count between 2 and 3 then '2-3 Seasons' when season_count between 4 and 5 then '4-5 Seasons' when season_count between 6 and 9 then '6-9 Seasons' when season_count >= 10 then '10 Seasons and More' end as season_category
From tv_show_seasons)

select season_category, count(distinct show_id) as Tv_Show_Count, cast((count(distinct show_id) * 100.0/(select count(distinct show_id) as Tv_Show_Count from tv_show_seasons)) as decimal(10,2)) as season_category_percentage, (select count(distinct show_id) as tv_show_count from tv_show_seasons) as Total_Tv_Shows
from Season_category_Groups
Group by season_category
Order by Tv_Show_Count DESC

--Average Season Count by Genre
--Classic & Cult Tv have the highest average season count at a count of 5.68 compared to the next highest at 2.65
--Classic & Cult Tv only contain 28 distinct titles, International TV Shows have the largest at 1,351 despite only averaging 1.41 Seasons
--International Tv Shows are still the Genre with the highest TV Show count
--Only 8 out of 22 genres(36.36%) have an average season count greater than 2 seasons
;with tv_show_seasons as (Select show_id, title, type, duration_fix, try_cast(replace(replace(duration_fix, ' Seasons', ''), ' Season', '') as int)  as season_count, release_year, listed_in
From Netflix_Titles_cleaned
Where type = 'Tv Show')

Select TRIM(g.value) as genre, count(distinct show_id) as distinct_tv_show_count, cast(avg(cast(season_count as decimal(10,2))) as decimal(10,2))  as average_season_count, min(season_count) as minimum_season_count, max(season_count) as maximum_season_count
From tv_show_seasons
Cross Apply string_split(cast(listed_in as varchar(max)), ',') as g
where listed_in is not null and trim(g.value) <> ''
Group by TRIM(g.value)
order by cast(avg(cast(season_count as decimal(10,2))) as decimal(10,2)) DESC

--Season Count Analysis by Decade
--The 1960s have the highest average season count at 6.00, but only have 2 tv shows
--The Maximum Season Count for the 1960s is 8 with a minimum of 4
--The 2010s have the highest tv show count with a count of 1743 tv shows represeneting 65.13% of the TV Show catalog
--The 2010s and 2020s account for 93.20% of all Tv Shows
;with tv_show_seasons as (Select show_id, title, type, duration_fix, try_cast(replace(replace(duration_fix, ' Seasons', ''), ' Season', '') as int)  as season_count, release_year, listed_in
From Netflix_Titles_cleaned
Where type = 'Tv Show')

Select (release_year/10) * 10 as decade, count(distinct show_id) as distinct_tv_show_count, cast(avg(cast(season_count as decimal(10,2))) as decimal(10,2)) as average_season_count, min(season_count) as minimum_season_count, max(season_count) as maximum_season_count
From tv_show_seasons
Where release_year is not null
Group by (release_year/10) * 10
order by cast(avg(cast(season_count as decimal(10,2))) as decimal(10,2)) DESC

--Tv Show Season Count Data Quality Validation
--All 2676 TV Show Seasons are valid
--0 Null Season Counts and 0 Invalid Season Counts
;with tv_show_seasons as (Select show_id, title, type, duration_fix, try_cast(replace(replace(duration_fix, ' Seasons', ''), ' Season', '') as int)  as season_count, release_year, listed_in
From Netflix_Titles_cleaned
Where type = 'Tv Show')

Select count(distinct show_id) as total_tv_shows, sum(case when season_count > 0 then 1 else 0 end) as valid_season_counts, sum(case when season_count is null then 1 else 0 end) as null_season_counts, sum(case when season_count <= 0 then 1 else 0 end) as invalid_season_counts
From tv_show_seasons;

----------Cast Analysis-------------

-- Cast Data Completeness Analysis by Content Type
--Movies have more missing cast records in absolute numbers(475 v. 350)
--TV Shows have a higher missing cast percentage by 5.33 percentage points
--Overall, 7982 out of 8,807 titles contain populated cast information
SELECT
    type,
    COUNT(DISTINCT show_id) AS show_id_count,

    SUM(CASE
        WHEN [cast] IS NOT NULL
        AND TRIM(CAST([cast] AS VARCHAR(MAX))) <> ''
        THEN 1 ELSE 0
    END) AS valid_cast_count,

    SUM(CASE
        WHEN [cast] IS NULL
        OR TRIM(CAST([cast] AS VARCHAR(MAX))) = ''
        THEN 1 ELSE 0
    END) AS missing_cast_count,

    CAST(
        SUM(CASE
            WHEN [cast] IS NULL
            OR TRIM(CAST([cast] AS VARCHAR(MAX))) = ''
            THEN 1 ELSE 0
        END) * 100.0
        / NULLIF(COUNT(DISTINCT show_id), 0)
        AS DECIMAL(10,2)
    ) AS missing_cast_percentage

FROM Netflix_Titles_cleaned
GROUP BY type;

--Indiviual Cast Member Extraction
Select show_id, title, type, trim(g.value) as cast_member
From Netflix_Titles_cleaned
Cross Apply string_split(cast([cast] as varchar(max)), ',') as g
where [cast] is not null and trim(g.value) <> ''

-- Top 10 Cast Members by Movie Appearances
-- Anupam Kher leads with 42 distinct movie titles.
-- Shah Rukh Khan ranks second with 35 titles.
-- Rankings reflect catalog appearances, not popularity.
-- 475 movies are missing cast information.
;with cast_member_extraction as (Select show_id, title, type, trim(g.value) as cast_member
From Netflix_Titles_cleaned
Cross Apply string_split(cast([cast] as varchar(max)), ',') as g
where [cast] is not null and trim(g.value) <> '')

select Top 10 cast_member, count(distinct show_id) as Movie_count
from cast_member_extraction
Where type = 'movie'
Group by cast_member
Order by count(distinct show_id) DESC

-- Top 10 Cast Members by TV Show Appearances
-- Takahiro Sakurai leads with 25 distinct TV shows.
-- Yuki Kaji ranks second with 19 titles.
-- 350 TV shows are missing cast information.
-- Rankings may be affected by missing cast credits.
;with cast_member_extraction as (Select show_id, title, type, trim(g.value) as cast_member
From Netflix_Titles_cleaned
Cross Apply string_split(cast([cast] as varchar(max)), ',') as g
where [cast] is not null and trim(g.value) <> '')

select Top 10 cast_member, count(distinct show_id) as Tv_Show_count
from cast_member_extraction
Where type = 'Tv Show'
Group by cast_member
Order by count(distinct show_id) DESC

--Analysis to find any missing or duplicate show ids
--There are no missing or duplicate show ids
select count(*) as total_row_count, count(distinct show_id) as Distinct_show_id_count, sum(case when type = 'Movie' then 1 else 0 end) as movie_count, sum(case when type = 'Tv Show' then 1 else 0 end) as TV_Show_count, sum(case when show_id is null then 1 else 0 end) as missing_show_id_count, count(show_id) - count(distinct show_id) as duplicate_show_ids
From Netflix_Titles_cleaned

--Missing Values Analysis
--Directors have the Highest Missing Data at 29.91%
--5 out of the 10 columns dont have any missing values
--Country information is missing for 9.44% of titles
--Cast information is missing for 9.37%
--7 titles have missing ratings after data cleaning
select sum(case when title is null or trim(cast(title as varchar(max))) = '' then 1 else 0 end) as missing_title_count, sum(case when director is null or trim(cast(director as varchar(max))) = '' then 1 else 0 end) as missing_director_count, sum(case when release_year is null then 1 else 0 end) as missing_release_year_count, sum(case when type is null or trim(cast(type as varchar(max))) = '' then 1 else 0 end) as missing_type_count, sum(case when [cast] is null or trim(cast([cast] as varchar(max))) = '' then 1 else 0 end) as missing_cast_count, sum(case when date_added is null or trim(cast(date_added as varchar(max))) = '' then 1 else 0 end) as missing_date_added_count, sum(case when rating_fix is null or trim(cast(rating_fix as varchar(max))) = '' then 1 else 0 end) as missing_rating_count, sum(case when duration_fix is null or trim(cast(duration_fix as varchar(max))) = '' then 1 else 0 end) as missing_duration_fixed_count, sum(case when listed_in is null or trim(cast(listed_in as varchar(max))) = '' then 1 else 0 end) as missing_listed_in_count, sum(case when country is null or trim(cast(country as varchar(max))) ='' then 1 else 0 end) as missing_country_count
From Netflix_Titles_cleaned;

-- Movie Duration Validation
-- Total movies: 6,131
-- Valid movie durations: 6,131 (100%)
-- NULL durations: 0
-- Invalid durations (zero or negative): 0
-- All movie durations convert to positive integers.
-- Validation status: PASSED
;with duration_in_minutes as (select show_id, title, type, duration_fix, Try_cast(replace(duration_fix, ' min', '') as INT) as duration_minutes, release_year
From Netflix_Titles_cleaned
where type = 'Movie')

select count(*) as total_movies, sum(case when duration_minutes > 0 then 1 else 0 end) as valid_duration_count, sum(case when duration_minutes is null then 1 else 0 end) as null_duration_count, sum(case when duration_minutes <= 0 then 1 else 0 end) as invalid_duration_count
from duration_in_minutes;

--TV Show Season Validation
--Total TV Shows:2676
--Valid Season Count: 2676(100%)
--Null Season Counts: 0
--Invalid Season Counts (zero or negative): 0
--All TV Show season values succesfully convert to positive integers
--Validation Status: Passed
;with tv_show_seasons as (Select show_id, title, type, duration_fix, try_cast(replace(replace(duration_fix, ' Seasons', ''), ' Season', '') as int)  as season_count, release_year, listed_in
From Netflix_Titles_cleaned
Where type = 'Tv Show')

select count(distinct show_id) as total_tv_shows, sum(case when season_count > 0 then 1 else 0 end) as valid_season_counts, sum(case when season_count is null then 1 else 0 end) as null_season_count, sum(case when season_count <=0 then 1 else 0 end) as invalid_season_count
From tv_show_seasons;

--Genre Extraction Validation
--Total extracted genre rows: 19,323
--Distinct Titles: 8,807
--Distinct Genres: 42
--Null genres: 0
--Blank gneres: 0
--Average genre assignements per title: 2.19
--All original titles preserved during extraction 
--Validatoion status: Passed
;with genre_extract as (select show_id, title, trim(g.value) as genre
From Netflix_Titles_cleaned
Cross Apply string_split(cast(listed_in as varchar(max)), ',') as  g)

Select count(*) as total_genre_count, count(distinct show_id) as distinct_title_count, count(distinct genre) as distinct_genre_count, sum(case when genre is null then 1 else 0 end) as null_genre_count, sum(case when genre = '' then 1 else 0 end) as invalid_genre_count
From genre_extract;

--Country Extraction Validation
--Total Extract county rows: 10,019
--Distinct Title Count: 7,976
--Distinct Nonblank Country Values: 122
--Valid nonblank country assignements: 10,012
--Blank country assignments: 7
--Null Country alignments: 0
--Titles missing country information: 831
--Blank assignments excluded from country analysis
--Validation Status:Passed with documented limitations
;WITH country_extract AS (
    SELECT
        show_id,
        title,
        TRIM(g.value) AS country
    FROM Netflix_Titles_cleaned
    CROSS APPLY STRING_SPLIT(
        CAST(country AS VARCHAR(MAX)), ','
    ) AS g
)

select count(*) total_country_count, count(distinct show_id) as distinct_show_id, count(distinct Nullif(country, '')) as distinct_country_count, sum(case when country <> '' then 1 else 0 end) as valid_country_count, sum(case when country = '' then 1 else 0 end) as blank_country_count, sum(case when country is null then 1 else 0 end) as null_country_count
from country_extract;

--Cast Extraction Validation
--Total cast assignments: 64,126
--Distinct Title Count: 7,982
--Distinct Cast Member Names: 36,419
--Valid nonblank cast assignments: 64,126
--Null Cast members: 0
--Blank cast members: 0
--Titles missing cast information: 825
--Average cast assignments per population title: 8.03
--Validation Status: Passed
;with cast_member_extraction as (Select show_id, title, type, trim(g.value) as cast_member
From Netflix_Titles_cleaned
Cross Apply string_split(cast([cast] as varchar(max)), ',') as g)

select count(*) as total_cast_rows, count(distinct show_id) as distinct_title_count, count(distinct cast_member) as distinct_cast_member_count, sum(case when cast_member is null then 1 else 0 end) as null_cast_count, sum(case when cast_member <> ''then 1 else 0 end) as valid_cast_member_count, sum(case when cast_member = '' then 1 else 0 end) as blank_cast_members
from cast_member_extraction

