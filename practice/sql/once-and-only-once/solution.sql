-- For each endpoint: Har API endpoint ke liye alag-alag.



-- One-off latency: Aisi latency jo us endpoint ke liye poore data mein exactly ek baar aayi ho.



-- Highest: Un one-time latencies mein sabse badi value.



-- Worst first: Sabse badi latency wala endpoint sabse upar.



WITH latency_counts AS (
    SELECT
        endpoint,
        latency,
        COUNT(*) AS frequency
    FROM api_calls
    GROUP BY endpoint, latency
),

one_off_latencies AS (
    SELECT
        endpoint,
        latency
    FROM latency_counts
    WHERE frequency = 1
)

SELECT
    endpoint,
    MAX(latency) AS rarest_highest
FROM one_off_latencies
GROUP BY endpoint
ORDER BY rarest_highest DESC;
