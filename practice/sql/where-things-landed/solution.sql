with ranked as(SELECT
    svc_name,
    version,
    dur_secs,
    ROW_NUMBER() OVER (
    PARTITION BY svc_name
    ORDER BY deploy_at DESC, log_id DESC
) as rnk
FROM deploy_logs)

select 
  svc_name,
    version,
    dur_secs
from ranked where rnk=1
;
