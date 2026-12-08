WITH calculated AS (

    SELECT
        platform,

        COUNT(
            CASE WHEN status = 'delivered'
            THEN 1 END
        ) AS total_notifications,

        COUNT(
            CASE WHEN opened = TRUE
            AND status = 'delivered'
            THEN 1 END
        ) AS success,

        COUNT(
            CASE WHEN opened = FALSE
            AND status = 'delivered'
            THEN 1 END
        ) AS failed

    FROM push_notifs_2fa
    GROUP BY platform
)

SELECT
    platform,

    ROUND(
        1.0 * success / total_notifications, 2
    ) AS confirmed_rate,

    ROUND(
        1.0 * failed / total_notifications, 2
    ) AS ignored_rate

FROM calculated

ORDER BY confirmed_rate DESC;
