with joined_ads_users as(
  select 
    u.user_id
  , u.age_bucket
  , a.revenue
  
  from ad_impressions as a
  inner join
    users as u
  on a.user_id=u.user_id
where u.age_bucket is not null
)
  
select age_bucket, sum(revenue) as total_revenue

from joined_ads_users 
group by age_bucket
order by total_revenue desc
