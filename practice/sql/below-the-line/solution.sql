select count(*) as low_severity_count from dq_checks where EXTRACT(YEAR FROM run_at)='2026' and lower(severity)='low'
