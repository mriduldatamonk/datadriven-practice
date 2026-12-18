/*
REVISION NOTES (Travelport - Top Busiest API Slots):

1. EXTRACT vs DATE_TRUNC:
   DATE_TRUNC poora timestamp deta hai (jaise '2026-07-07 06:00:00'), hour number nahi. Jab bhi din ke ghante (0-23) nikalne ho, hamesha EXTRACT(HOUR FROM col) use karo.

2. DENSE_RANK mein PARTITION BY kyu nahi lagaya:
   PARTITION BY matlab har group ka alag leaderboard. Yahan humein sabhi (status, slot) pairs ko ek hi common race mein rank karna hai, har status ka alag nahi.
   (Logic check: Ek status mein max 3 hi slots hain—Morning, Early, Late. Agar partition karte toh har group mein max 3 rows hoti aur rnk <= 4 ka koi matlab hi nahi bachta!)

3. GROUP BY mein seg_hours na likhne par bhi error kyu nahi aaya:
   BigQuery smart hai—woh pehchan leta hai ki time_segment aur seg_hours ka 1-to-1 relation hai (Morning matlab hamesha 12.0). Isse Functional Dependency kehte hain.
   Par Postgres/Snowflake mein yeh query error degi, isliye safe side ke liye GROUP BY mein seg_hours likhna best practice hai.

4. ORDER BY mein tie-breaker kyu zaroori hai:
   BigQuery parallel processing karta hai, isliye jab do rows ka rate tie hota hai (jaise 0.500), toh order random ho sakta hai. Extra tie-breaker (status ASC) lagane se output hamesha fixed order mein aata hai.

5. Interview Follow-ups (250M Rows Scale & Edge Cases):
   - Pehle Filter, Baad Mein Window Function: 250M rows par sabse pehle `WHERE err_msg IS NOT NULL` aur `GROUP BY` karke data ko kuch hi rows mein shrink kiya, uske baad `DENSE_RANK()` lagaya. Isse memory overflow (shuffle spill) nahi hota.
   - Partitioning & Clustering (BigQuery): Production mein `api_calls` table ko `DATE(call_time)` par Partition aur `status` par Cluster karna chahiye taaki query scan cost kam rahe.
   - Empty String Edge Case: Agar `err_msg` mein NULL ki jagah blank space ('') aa sakta hai, toh `WHERE NULLIF(TRIM(err_msg), '') IS NOT NULL` use karna safe rehta hai.
*/



with segment as (
  select 
  status,
  case  
      when EXTRACT(HOUR FROM call_time) <12 then 'Morning'
      when EXTRACT(HOUR FROM call_time) between 12 and 15 then 'Early Afternoon'
      else 'Late Afternoon'
  end as time_segment,
  
  case 
      when EXTRACT(HOUR FROM call_time) <12 then 12.0
      when EXTRACT(HOUR FROM call_time) between 12 and 15 then 4.0
      else 8.0
  end as seg_hours
  from api_calls
  where err_msg is not null
),
agg as(
select status,
time_segment,
count(*) as call_count,
round(count(*)/seg_hours,3) as failures_per_hour
from segment
group by status, time_segment, seg_hours
),

ranked_slots as (
  select status, time_segment, call_count, failures_per_hour,
  dense_rank() over( order by failures_per_hour desc) as rnk
  from agg
)
select status, time_segment, call_count, failures_per_hour
from ranked_slots
where rnk<=4
order by failures_per_hour desc, call_count desc
