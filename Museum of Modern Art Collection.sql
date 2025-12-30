-- Which nationalities and genders are underrepresented in the collection?


SELECT 
    'Nationality' AS Category_Title,
    CASE 
        WHEN ar.Nationality = '' OR ar.Nationality IS NULL OR ar.Nationality = 'Nationality unknown' THEN 'Unknown Nationality'
        ELSE ar.Nationality
    END AS Nationality,
    COUNT(DISTINCT aw.ObjectID) AS artwork_count,
	ROUND(COUNT(DISTINCT aw.ObjectID) * 100.0 / SUM(COUNT(DISTINCT aw.ObjectID)) OVER(), 2) AS artwork_percentage
FROM Artists ar
LEFT JOIN Artworks aw 
ON ar.ConstituentID = aw.ConstituentID
GROUP BY Nationality

UNION ALL

SELECT 
    'Gender' AS Category_Title,
    CASE 
        WHEN ar.Gender = '' OR ar.Gender IS NULL OR ar.Gender = 'Gender unknown' THEN 'Unknown Gender'
        ELSE ar.Gender
    END AS Gender,
    COUNT(DISTINCT aw.ObjectID) AS artwork_count,
    ROUND(COUNT(DISTINCT aw.ObjectID) * 100.0 / SUM(COUNT(DISTINCT aw.ObjectID)) OVER(), 2) AS artwork_percentage
FROM Artists ar
LEFT JOIN Artworks aw 
ON ar.ConstituentID = aw.ConstituentID
GROUP BY Gender
ORDER BY Category_Title, artwork_count DESC;


-- Do longer careers correlate with more works in the collection?


SELECT 
    DisplayName as Artist_Name,
    ar.BeginDate,
    ar.EndDate,
    (ar.EndDate - ar.BeginDate) AS career_length_years,
    COUNT(DISTINCT aw.ObjectID) AS artwork_count,
    ROUND(COUNT(DISTINCT aw.ObjectID) * 1.0 / (ar.EndDate - ar.BeginDate), 2) AS artworks_per_year
FROM Artists ar
LEFT JOIN Artworks aw ON ar.ConstituentID = aw.ConstituentID
WHERE ar.BeginDate IS NOT NULL 
    AND ar.EndDate IS NOT NULL
    AND ar.EndDate > ar.BeginDate
    AND (ar.EndDate - ar.BeginDate) > 0
	AND ar.BeginDate != 0
GROUP BY ar.ConstituentID, ar.DisplayName, ar.Nationality, ar.BeginDate, ar.EndDate
ORDER BY career_length_years DESC, artwork_count DESC;


-- What are some statistics of the duration of film and video artworks in the collection?


SELECT 
    Classification,
    COUNT(*) AS artwork_count,
    TIME_FORMAT(SEC_TO_TIME(ROUND(AVG(Duration_sec))), '%H:%i:%s') AS avg_duration,
    TIME_FORMAT(SEC_TO_TIME(MIN(Duration_sec)), '%H:%i:%s') AS min_duration,
    TIME_FORMAT(SEC_TO_TIME(MAX(Duration_sec)), '%H:%i:%s') AS max_duration
FROM Artworks
WHERE Duration_sec IS NOT NULL 
    AND Duration_sec > 0
    AND Classification IN ('Film', 'Video')
GROUP BY Classification
ORDER BY Classification;


-- Which individuals/foundations have contributed the most artworks?


WITH donor_table AS (
    SELECT 
    Title,
    Artist,
    CreditLine,
    CASE 
        WHEN CreditLine LIKE '%Gift of%' THEN 
        TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(CreditLine, 'Gift of ', -1), ',', 1))
        WHEN CreditLine LIKE '%gift of%' THEN 
        TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(CreditLine, 'gift of ', -1), ',', 1))
    END AS donor
FROM Artworks
)
SELECT 
	RANK() OVER (ORDER BY COUNT(*) DESC) AS donor_rank,
    donor,
    COUNT(*) AS artworks_donated,
	ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage_of_donations
FROM donor_table
WHERE donor IS NOT NULL
GROUP BY donor
ORDER BY artworks_donated DESC;


-- What percentage of the collection is currently on view vs in storage?


SELECT 
    CASE 
        WHEN OnView IS NOT NULL AND OnView != '' THEN 'On Display'
        ELSE 'In Storage'
    END AS display_status,
    COUNT(*) AS artwork_count,
    CONCAT(ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2),'%') AS percentage
FROM Artworks
GROUP BY display_status
ORDER BY artwork_count DESC;


-- What is the trend of artworks acquired by year?


WITH decade_table AS (
    SELECT 
    YEAR(DateAcquired) AS year,
    CASE 
        WHEN YEAR(DateAcquired) < 1940 THEN '1930s'
        WHEN YEAR(DateAcquired) BETWEEN 1940 AND 1949 THEN '1940s'
        WHEN YEAR(DateAcquired) BETWEEN 1950 AND 1959 THEN '1950s'
        WHEN YEAR(DateAcquired) BETWEEN 1960 AND 1969 THEN '1960s'
        WHEN YEAR(DateAcquired) BETWEEN 1970 AND 1979 THEN '1970s'
        WHEN YEAR(DateAcquired) BETWEEN 1980 AND 1989 THEN '1980s'
        WHEN YEAR(DateAcquired) BETWEEN 1990 AND 1999 THEN '1990s'
        WHEN YEAR(DateAcquired) BETWEEN 2000 AND 2009 THEN '2000s'
        WHEN YEAR(DateAcquired) BETWEEN 2010 AND 2019 THEN '2010s'
        WHEN YEAR(DateAcquired) >= 2020 THEN '2020s'
        ELSE 'Unknown'
    END AS decade
FROM Artworks
WHERE DateAcquired IS NOT NULL 
    AND DateAcquired != ''
)
SELECT 
    year,
    decade,
    COUNT(*) AS total_acquisitions,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage_of_total
FROM decade_table
GROUP BY year, decade
ORDER BY percentage_of_total DESC;
