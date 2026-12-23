select date(session_start) as day, count(distinct user_id) from user_sessions 
group by date(session_start)
having count(distinct user_id)>=1
order by date(session_start)
