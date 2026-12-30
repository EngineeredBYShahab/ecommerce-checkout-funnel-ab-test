-- File: sql/02_segmented_funnel.sql
-- Purpose: Segment funnel by experiment_group & device_type and compute drop-off % using LAG()

WITH ordered_events AS (
    SELECT
        experiment_group,
        device_type,
        event_name,
        CASE event_name
            WHEN 'Landing Page' THEN 1
            WHEN 'Product View' THEN 2
            WHEN 'Add to Cart' THEN 3
            WHEN 'Checkout Started' THEN 4
            WHEN 'Payment Completed' THEN 5
        END AS step_order,
        COUNT(DISTINCT user_id) AS unique_users
    FROM checkout_ab_events
    GROUP BY experiment_group, device_type, event_name
),
funnel_with_lag AS (
    SELECT
        experiment_group,
        device_type,
        step_order,
        event_name,
        unique_users,
        LAG(unique_users) OVER (
            PARTITION BY experiment_group, device_type 
            ORDER BY step_order
        ) AS prev_step_users
    FROM ordered_events
)
SELECT
    experiment_group,
    device_type,
    step_order,
    event_name,
    unique_users,
    COALESCE(prev_step_users, unique_users) AS previous_step_users,
    ROUND(
        unique_users * 100.0 / NULLIF(COALESCE(prev_step_users, unique_users), 0), 
        2
    ) AS step_conversion_pct,
    ROUND(
        (COALESCE(prev_step_users, unique_users) - unique_users) * 100.0 
        / NULLIF(COALESCE(prev_step_users, unique_users), 0), 
        2
    ) AS drop_off_pct
FROM funnel_with_lag
ORDER BY experiment_group, device_type, step_order
