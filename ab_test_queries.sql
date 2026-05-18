USE ab_testing;

-- ============================================================
-- MARKETING A/B TEST ANALYSIS
-- did showing ads actually drive more conversions?
-- ============================================================


-- quick look at what we're working with
SELECT COUNT(*) as total_users,
       SUM(converted) as total_conversions,
       ROUND(SUM(converted)/COUNT(*)*100, 2) as overall_conv_rate
FROM experiments;


-- group level breakdown
SELECT test_group,
       COUNT(*) as users,
       SUM(converted) as conversions,
       ROUND(SUM(converted)/COUNT(*)*100, 3) as conv_rate_pct
FROM experiments
GROUP BY test_group;


-- ============================================================
-- EXPERIMENT VALIDATION
-- need to make sure the groups are actually comparable
-- ============================================================

-- check if ad exposure is similar between groups
SELECT test_group,
       ROUND(AVG(total_ads), 2) as avg_ads,
       MIN(total_ads) as min_ads,
       MAX(total_ads) as max_ads,
       ROUND(STDDEV(total_ads), 2) as std_ads
FROM experiments
GROUP BY test_group;


-- day distribution by group — should be roughly equal
SELECT most_ads_day,
       ROUND(SUM(CASE WHEN test_group = 'ad' THEN 1 ELSE 0 END) / 
             SUM(CASE WHEN test_group = 'ad' THEN 1 ELSE 0 END + 
                 CASE WHEN test_group = 'psa' THEN 1 ELSE 0 END) * 100, 1) as ad_pct,
       ROUND(SUM(CASE WHEN test_group = 'psa' THEN 1 ELSE 0 END) / 
             SUM(CASE WHEN test_group = 'ad' THEN 1 ELSE 0 END + 
                 CASE WHEN test_group = 'psa' THEN 1 ELSE 0 END) * 100, 1) as psa_pct
FROM experiments
GROUP BY most_ads_day;

-- actually that's confusing, lets just do counts
SELECT test_group, most_ads_day, COUNT(*) as users
FROM experiments
GROUP BY test_group, most_ads_day
ORDER BY test_group, FIELD(most_ads_day, 'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday');


-- ============================================================
-- CONVERSION ANALYSIS
-- ============================================================

-- conversion by day of week for each group
SELECT most_ads_day,
       ROUND(SUM(CASE WHEN test_group='ad' AND converted=1 THEN 1 ELSE 0 END) /
             SUM(CASE WHEN test_group='ad' THEN 1 ELSE 0 END) * 100, 3) as ad_conv_rate,
       ROUND(SUM(CASE WHEN test_group='psa' AND converted=1 THEN 1 ELSE 0 END) /
             SUM(CASE WHEN test_group='psa' THEN 1 ELSE 0 END) * 100, 3) as psa_conv_rate,
       ROUND(
           (SUM(CASE WHEN test_group='ad' AND converted=1 THEN 1 ELSE 0 END) /
            SUM(CASE WHEN test_group='ad' THEN 1 ELSE 0 END) -
            SUM(CASE WHEN test_group='psa' AND converted=1 THEN 1 ELSE 0 END) /
            SUM(CASE WHEN test_group='psa' THEN 1 ELSE 0 END)) * 100, 3
       ) as lift_pp
FROM experiments
GROUP BY most_ads_day
ORDER BY FIELD(most_ads_day, 'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday');


-- conversion by hour
SELECT most_ads_hour,
       ROUND(SUM(CASE WHEN test_group='ad' AND converted=1 THEN 1 ELSE 0 END) /
             SUM(CASE WHEN test_group='ad' THEN 1 ELSE 0 END) * 100, 3) as ad_conv,
       ROUND(SUM(CASE WHEN test_group='psa' AND converted=1 THEN 1 ELSE 0 END) /
             SUM(CASE WHEN test_group='psa' THEN 1 ELSE 0 END) * 100, 3) as psa_conv
FROM experiments
GROUP BY most_ads_hour
ORDER BY most_ads_hour;


-- conversion by time bucket
SELECT hour_bucket,
       COUNT(*) as total_users,
       SUM(CASE WHEN test_group='ad' THEN 1 END) as ad_users,
       SUM(CASE WHEN test_group='psa' THEN 1 END) as psa_users,
       ROUND(SUM(CASE WHEN test_group='ad' AND converted=1 THEN 1 ELSE 0 END) /
             SUM(CASE WHEN test_group='ad' THEN 1 ELSE 0 END) * 100, 3) as ad_conv,
       ROUND(SUM(CASE WHEN test_group='psa' AND converted=1 THEN 1 ELSE 0 END) /
             SUM(CASE WHEN test_group='psa' THEN 1 ELSE 0 END) * 100, 3) as psa_conv
FROM experiments
GROUP BY hour_bucket
ORDER BY FIELD(hour_bucket, 'Night (0-5)', 'Morning (6-11)', 'Afternoon (12-17)', 'Evening (18-23)');


-- ============================================================
-- AD EXPOSURE ANALYSIS
-- ============================================================

-- conversion rate by exposure bucket
SELECT ad_bucket,
       COUNT(*) as users,
       SUM(converted) as conversions,
       ROUND(SUM(converted)/COUNT(*)*100, 3) as conv_rate
FROM experiments
WHERE test_group = 'ad'
GROUP BY ad_bucket
ORDER BY FIELD(ad_bucket, '1-10','11-25','26-50','51-100','101-200','200+');


-- top 20 users by ad exposure — did they convert?
SELECT user_id, total_ads, converted, most_ads_day, most_ads_hour
FROM experiments
WHERE test_group = 'ad'
ORDER BY total_ads DESC
LIMIT 20;


-- exposure percentiles using window functions
-- wanted to use PERCENTILE_CONT but mysql doesn't have it lol
SELECT test_group,
       MIN(total_ads) as p0,
       MAX(CASE WHEN row_pct <= 0.25 THEN total_ads END) as p25,
       MAX(CASE WHEN row_pct <= 0.50 THEN total_ads END) as p50,
       MAX(CASE WHEN row_pct <= 0.75 THEN total_ads END) as p75,
       MAX(CASE WHEN row_pct <= 0.90 THEN total_ads END) as p90,
       MAX(CASE WHEN row_pct <= 0.95 THEN total_ads END) as p95,
       MAX(total_ads) as p100
FROM (
    SELECT test_group, total_ads,
           PERCENT_RANK() OVER (PARTITION BY test_group ORDER BY total_ads) as row_pct
    FROM experiments
) ranked
GROUP BY test_group;


-- ============================================================
-- ADVANCED: CUMULATIVE CONVERSION BY EXPOSURE
-- using window functions
-- ============================================================

-- running conversion rate as we increase exposure threshold
-- only for ad group
WITH exposure_buckets AS (
    SELECT total_ads,
           COUNT(*) as users_at_level,
           SUM(converted) as conv_at_level
    FROM experiments
    WHERE test_group = 'ad'
    GROUP BY total_ads
),
running AS (
    SELECT total_ads,
           users_at_level,
           conv_at_level,
           SUM(users_at_level) OVER (ORDER BY total_ads) as cumulative_users,
           SUM(conv_at_level) OVER (ORDER BY total_ads) as cumulative_conversions
    FROM exposure_buckets
)
SELECT total_ads,
       cumulative_users,
       cumulative_conversions,
       ROUND(cumulative_conversions/cumulative_users*100, 3) as running_conv_rate
FROM running
WHERE total_ads IN (1, 5, 10, 25, 50, 100, 150, 200, 300, 500, 1000)
ORDER BY total_ads;


-- ============================================================
-- SEGMENTED LIFT ANALYSIS
-- which segments have the strongest ad effect?
-- ============================================================

-- lift by day with user counts
SELECT most_ads_day,
       SUM(CASE WHEN test_group='ad' THEN 1 END) as ad_n,
       SUM(CASE WHEN test_group='psa' THEN 1 END) as psa_n,
       ROUND(SUM(CASE WHEN test_group='ad' AND converted=1 THEN 1 ELSE 0 END) /
             SUM(CASE WHEN test_group='ad' THEN 1 ELSE 0 END) * 100, 3) as ad_rate,
       ROUND(SUM(CASE WHEN test_group='psa' AND converted=1 THEN 1 ELSE 0 END) /
             SUM(CASE WHEN test_group='psa' THEN 1 ELSE 0 END) * 100, 3) as psa_rate,
       ROUND(
           (SUM(CASE WHEN test_group='ad' AND converted=1 THEN 1 ELSE 0 END) /
            SUM(CASE WHEN test_group='ad' THEN 1 ELSE 0 END)) /
           (SUM(CASE WHEN test_group='psa' AND converted=1 THEN 1 ELSE 0 END) /
            SUM(CASE WHEN test_group='psa' THEN 1 ELSE 0 END)) - 1, 3
       ) * 100 as relative_lift_pct
FROM experiments
GROUP BY most_ads_day
ORDER BY relative_lift_pct DESC;


-- heavy vs light users — does the ad effect differ?
WITH user_segments AS (
    SELECT *,
           CASE 
               WHEN total_ads <= 10 THEN 'light'
               WHEN total_ads <= 50 THEN 'medium'
               WHEN total_ads <= 200 THEN 'heavy'
               ELSE 'power'
           END as exposure_segment
    FROM experiments
)
SELECT exposure_segment,
       test_group,
       COUNT(*) as users,
       SUM(converted) as conversions,
       ROUND(SUM(converted)/COUNT(*)*100, 3) as conv_rate
FROM user_segments
GROUP BY exposure_segment, test_group
ORDER BY FIELD(exposure_segment, 'light','medium','heavy','power'), test_group;


-- ============================================================
-- SUMMARY STATS FOR DASHBOARD
-- exporting these for tableau
-- ============================================================

-- overall experiment summary
SELECT 
    COUNT(*) as total_users,
    SUM(CASE WHEN test_group='ad' THEN 1 END) as ad_users,
    SUM(CASE WHEN test_group='psa' THEN 1 END) as psa_users,
    SUM(converted) as total_conversions,
    ROUND(SUM(converted)/COUNT(*)*100, 2) as overall_conv_rate,
    ROUND(SUM(CASE WHEN test_group='ad' AND converted=1 THEN 1 ELSE 0 END) /
          SUM(CASE WHEN test_group='ad' THEN 1 ELSE 0 END) * 100, 3) as ad_conv_rate,
    ROUND(SUM(CASE WHEN test_group='psa' AND converted=1 THEN 1 ELSE 0 END) /
          SUM(CASE WHEN test_group='psa' THEN 1 ELSE 0 END) * 100, 3) as psa_conv_rate
FROM experiments;