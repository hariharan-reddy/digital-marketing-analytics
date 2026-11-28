CREATE DATABASE dm_analytics;
USE dm_analytics;

CREATE TABLE stg_marketing (
  Record_ID VARCHAR(20), 
  `Date` VARCHAR(20),
  Campaign_Name VARCHAR(60),
  Marketing_Channel VARCHAR(40),
  Campaign_Objective VARCHAR(40),
  Ad_Platform VARCHAR(40),
  Region VARCHAR(20),
  Device VARCHAR(20),
  Audience_Segment VARCHAR(40),
  Impressions VARCHAR(20),
  Clicks VARCHAR(20),
  Ad_Spend_INR VARCHAR(30),
  Leads VARCHAR(20),
  Conversions VARCHAR(20),
  New_Customers VARCHAR(20),
  Attributed_Revenue_INR VARCHAR(30),
  Engagements VARCHAR(20)
);


-- Task 1: Dataset Overview and Initial Assessment

SELECT COUNT(*) AS rows_loaded FROM stg_marketing;

-- 1.Rows, unique IDs, columns

SELECT COUNT(*) AS total_rows,
COUNT(DISTINCT Record_ID) AS unique_ids 
FROM stg_marketing;

DESCRIBE stg_marketing;

-- 2.Missing values

SELECT
SUM(NULLIF(TRIM(Region),'') IS NULL) AS missing_region,
SUM(NULLIF(TRIM(Audience_Segment),'') IS NULL) AS missing_audience,
SUM(NULLIF(TRIM(Clicks),'') IS NULL) AS missing_clicks,
SUM(NULLIF(TRIM(Ad_Spend_INR),'') IS NULL) AS missing_spend
FROM stg_marketing;

-- 3.Duplicates

SELECT Record_ID, COUNT(*) AS times 
FROM stg_marketing 
GROUP BY Record_ID HAVING COUNT(*) > 1;

-- 4.Invalid dates and date range

SELECT Record_ID, `Date` 
FROM stg_marketing 
WHERE STR_TO_DATE(`Date`,'%d-%m-%Y') IS NULL;

SELECT MIN(STR_TO_DATE(`Date`,'%d-%m-%Y')) AS first_day, 
MAX(STR_TO_DATE(`Date`,'%d-%m-%Y')) AS last_day FROM stg_marketing;

-- 5.Inconsistent text 

SELECT Device COLLATE utf8mb4_bin AS device_spelling,
COUNT(*) AS records 
FROM stg_marketing 
GROUP BY Device COLLATE utf8mb4_bin;

-- 6.Logic checks 

SELECT
SUM(CAST(Conversions   AS UNSIGNED) > CAST(Leads AS UNSIGNED)) AS conversions_more_than_leads,
SUM(CAST(New_Customers AS UNSIGNED) > CAST(Conversions AS UNSIGNED)) AS newcust_more_than_conversions,
SUM(CAST(Clicks        AS UNSIGNED) > CAST(Impressions AS UNSIGNED)) AS clicks_more_than_impressions
FROM stg_marketing
WHERE Clicks <> '';

-- 7.Unusual values 

SELECT Record_ID, Campaign_Name, Ad_Spend_INR, Attributed_Revenue_INR
FROM stg_marketing 
ORDER BY CAST(Ad_Spend_INR AS DECIMAL(12,2)) DESC LIMIT 10;

SELECT Record_ID, Campaign_Name, Ad_Spend_INR, Attributed_Revenue_INR
FROM stg_marketing 
ORDER BY CAST(Attributed_Revenue_INR AS DECIMAL(14,2)) DESC LIMIT 10;


-- Clean the data

SET SQL_SAFE_UPDATES = 0;

-- 1.Copy the raw table and drop the duplicate 

CREATE TABLE dm_clean AS
SELECT DISTINCT *
FROM stg_marketing;

-- 2.Remove extra spaces from the text columns

UPDATE dm_clean
SET Record_ID = TRIM(Record_ID),
Campaign_Name = TRIM(Campaign_Name),
Marketing_Channel = TRIM(Marketing_Channel),
Campaign_Objective = TRIM(Campaign_Objective),
Ad_Platform = TRIM(Ad_Platform),
Region = TRIM(Region),
Device = TRIM(Device),
Audience_Segment = TRIM(Audience_Segment);
    
-- 3.Make the device names consistent

UPDATE dm_clean SET Device = 'Mobile'  WHERE LOWER(Device) = 'mobile';
UPDATE dm_clean SET Device = 'Desktop' WHERE LOWER(Device) = 'desktop';
UPDATE dm_clean SET Device = 'Tablet'  WHERE LOWER(Device) = 'tablet';

-- 4.Blank Region / Audience -> "Unknown"

UPDATE dm_clean SET Region = 'Unknown'           
WHERE Region = ''           
OR Region IS NULL;

UPDATE dm_clean SET Audience_Segment = 'Unknown' 
WHERE Audience_Segment = '' 
OR Audience_Segment IS NULL;

-- 5.Add flag columns so the problem rows stay visible

ALTER TABLE dm_clean
ADD COLUMN Flag_Bad_Date TINYINT DEFAULT 0,
ADD COLUMN Flag_Missing_Clicks TINYINT DEFAULT 0,
ADD COLUMN Flag_Missing_Spend TINYINT DEFAULT 0;

UPDATE dm_clean
SET Flag_Bad_Date = 1
WHERE `Date` NOT LIKE '__-__-____';

UPDATE dm_clean 
SET Flag_Missing_Clicks = 1 
WHERE Clicks = ''       
OR Clicks IS NULL;

UPDATE dm_clean
SET Flag_Missing_Spend = 1
WHERE Ad_Spend_INR IS NULL;

-- 6.blank clicks / spend -> NULL

UPDATE dm_clean 
SET Clicks = NULL 
WHERE Clicks = '';

-- Blank spend is already NULL after import, so no update is needed 

ALTER TABLE dm_clean ADD COLUMN Campaign_Date DATE,
ADD COLUMN Month_Key CHAR(7), 
ADD COLUMN Month_Name VARCHAR(10);

-- 7.Turn the text date into a real DATE

UPDATE dm_clean
SET Campaign_Date = STR_TO_DATE(`Date`, '%d-%m-%Y')
WHERE Flag_Bad_Date = 0;

UPDATE dm_clean
SET Month_Key  = DATE_FORMAT(Campaign_Date, '%Y-%m'),
    Month_Name = MONTHNAME(Campaign_Date)
WHERE Campaign_Date IS NOT NULL;

-- 8.change the number columns from text to number types

ALTER TABLE dm_clean
    MODIFY Impressions INT,
    MODIFY Clicks INT,
    MODIFY Ad_Spend_INR DECIMAL(12,2),
    MODIFY Leads INT,
    MODIFY Conversions INT,
    MODIFY New_Customers INT,
    MODIFY Attributed_Revenue_INR DECIMAL(14,2),
    MODIFY Engagements INT;

-- Validate the cleaning

SELECT COUNT(*) 
AS rows_clean, 
COUNT(DISTINCT Record_ID) AS unique_ids 
FROM dm_clean;

SELECT Device, 
COUNT(*) AS n 
FROM dm_clean 
GROUP BY Device;

SELECT SUM(Flag_Bad_Date) 
AS bad_date, 
SUM(Flag_Missing_Clicks) AS no_clicks, 
SUM(Flag_Missing_Spend) AS no_spend 
FROM dm_clean; 

-- Totals check:
   
SELECT SUM(Impressions) AS impressions, 
SUM(Clicks) AS clicks, 
ROUND(SUM(Ad_Spend_INR),2) AS spend,
SUM(Leads) AS leads, 
SUM(Conversions) AS conversions, 
SUM(New_Customers) AS new_customers,
ROUND(SUM(Attributed_Revenue_INR),2) AS revenue,
SUM(Engagements) AS engagements
FROM dm_clean;

-- Task 2: Business questions

-- Which campaigns bring the most traffic?
-- Which bring the most conversions and revenue?
-- Which are cheapest per result?
-- How does performance change month to month?
-- Which channel, device, region or audience works best?
-- Where is spend wasted?

-- Hypotheses 

-- Hypotheses tested in this analysis:
-- H1: A campaign with cheap clicks may not have cheap conversions. A click is not a sale.
-- H2: Spend share and revenue share don't match. Some campaigns eat a lot of money but earn little.
-- H3: Awareness ads (YouTube) look weak on ROAS because their job is to be seen, not to sell.


-- Task 3: Calculate the Digital Marketing KPI’s

-- Overall KPIs.    
    
SELECT
ROUND(SUM(Clicks)/NULLIF(SUM(Impressions),0)*100,2) AS CTR_pct,
ROUND(SUM(Conversions)/NULLIF(SUM(Clicks),0)*100,2) AS CVR_pct,
ROUND(SUM(Ad_Spend_INR)/NULLIF(SUM(Clicks),0),2) AS CPC,
ROUND(SUM(Ad_Spend_INR)/NULLIF(SUM(Conversions),0),2) AS CPA,
ROUND(SUM(Attributed_Revenue_INR)/NULLIF(SUM(Ad_Spend_INR),0),2) AS ROAS,
ROUND(SUM(Ad_Spend_INR)/NULLIF(SUM(New_Customers),0),2) AS CAC
FROM dm_clean;

-- The one reusable KPI template:

CREATE OR REPLACE VIEW campaign_kpi AS
SELECT
Campaign_Name,
COUNT(*) AS records,
SUM(Impressions) AS impressions,
SUM(Clicks) AS clicks,
ROUND(SUM(Ad_Spend_INR), 0) AS spend_inr,
SUM(Conversions) AS conversions,
SUM(New_Customers) AS new_customers,
ROUND(SUM(Attributed_Revenue_INR), 0) AS revenue_inr,
ROUND(SUM(Clicks) / NULLIF(SUM(Impressions), 0) * 100, 2) AS CTR_pct,
ROUND(SUM(Conversions) / NULLIF(SUM(Clicks), 0) * 100, 2) AS CVR_pct,
ROUND(SUM(Ad_Spend_INR) / NULLIF(SUM(Clicks), 0), 2) AS CPC,
ROUND(SUM(Ad_Spend_INR) / NULLIF(SUM(Conversions), 0), 2) AS CPA,
ROUND(SUM(Attributed_Revenue_INR) / NULLIF(SUM(Ad_Spend_INR), 0), 2) AS ROAS,
ROUND(SUM(Ad_Spend_INR) / NULLIF(SUM(New_Customers), 0), 2) AS CAC
FROM dm_clean
GROUP BY Campaign_Name;

-- Show it, best ROAS first
SELECT * FROM campaign_kpi ORDER BY ROAS DESC;    


-- Task 4: Exploratory Data Analysis and Analytical Tasks

-- A. Descriptive Analysis
-- The KPI breakdowns by channel, platform, device, region, audience and month are built in the Power BI dashboard.

-- B. Spend share vs revenue share

-- Each campaign's share of total spend and total revenue
SELECT Campaign_Name,
ROUND(SUM(Ad_Spend_INR) * 100 /
(SELECT SUM(Ad_Spend_INR) FROM dm_clean), 1) AS spend_share_pct,
ROUND(SUM(Attributed_Revenue_INR) * 100 /
(SELECT SUM(Attributed_Revenue_INR) FROM dm_clean), 1) AS revenue_share_pct
FROM dm_clean
GROUP BY Campaign_Name
ORDER BY spend_share_pct DESC;

-- C. Monthly trend:

-- Month-by-month spend, revenue, conversions and ROAS 

SELECT Month_Key,
ROUND(SUM(Ad_Spend_INR), 0) AS spend,
ROUND(SUM(Attributed_Revenue_INR), 0) AS revenue,
SUM(Conversions) AS conversions,
ROUND(SUM(Attributed_Revenue_INR) / SUM(Ad_Spend_INR), 2) AS ROAS
FROM dm_clean
WHERE Campaign_Date IS NOT NULL
GROUP BY Month_Key
ORDER BY Month_Key;

-- D. Wasted spend: records with zero conversions:

SELECT Campaign_Name, 
COUNT(*) AS zero_conv_records, 
ROUND(SUM(Ad_Spend_INR),0) AS spend_with_no_conversion
FROM dm_clean 
WHERE Conversions = 0 
GROUP BY Campaign_Name 
ORDER BY spend_with_no_conversion DESC;

-- E. Do rankings change by volume, efficiency and value?

SELECT Campaign_Name,
RANK() OVER (ORDER BY conversions DESC) AS rank_by_volume, -- most conversions
RANK() OVER (ORDER BY ROAS DESC) AS rank_by_efficiency,  -- best ROAS
RANK() OVER (ORDER BY revenue_inr DESC) AS rank_by_value -- most revenue
FROM campaign_kpi
ORDER BY rank_by_efficiency;

-- F. Campaign × Audience ROAS 

SELECT Campaign_Name, Audience_Segment,
ROUND(SUM(Ad_Spend_INR),0) AS spend,
ROUND(SUM(Attributed_Revenue_INR)/NULLIF(SUM(Ad_Spend_INR),0),2) AS ROAS
FROM dm_clean 
GROUP BY Campaign_Name, 
Audience_Segment 
ORDER BY Campaign_Name, 
ROAS DESC;

-- Export the clean data

SELECT * FROM dm_clean;