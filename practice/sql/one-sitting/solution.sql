with avg_user as (
  select user_id, avg(session_duration_sec) as avg_dur_user
  from user_sessions
  where user_id=197
  group by user_id
)

select 197 as user_id, content_id, duration_seconds
from content_items where duration_seconds<=(select avg_dur_user from avg_user)
