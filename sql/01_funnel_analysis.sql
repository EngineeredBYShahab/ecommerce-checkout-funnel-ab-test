-- Funnel Analysis
-- objective: Calculate overall 5-step funnel counts, step-to-step conversion %, and overall conversion %.
WITH user_funnel AS(SELECT 
	COUNT(DISTINCT IF(event_name = 'Landing Page', user_id, NULL)) AS landing_users,
    COUNT(DISTINCT IF(event_name = 'Product View', user_id, NULL)) AS product_view_users,
    COUNT(DISTINCT IF(event_name = 'Add to Cart', user_id, NULL)) AS add_to_cart_users,
    COUNT(DISTINCT IF(event_name = 'Checkout Started', user_id, NULL)) AS checkout_started_users,
    COUNT(DISTINCT IF(event_name = 'Payment Completed', user_id, NULL)) AS payment_completed_users
FROM checkout_ab_events
)
SELECT
	landing_users,
    product_view_users,
    add_to_cart_users,
    checkout_started_users,
    payment_completed_users,
    100*(product_view_users/landing_users) as landing_page_to_product_view_pct,
    100*(add_to_cart_users/product_view_users) as product_view_to_add_to_cart_pct,
    100*(checkout_started_users/add_to_cart_users) as add_to_cart_to_checkout_started_pct,
	100*(payment_completed_users/checkout_started_users) as payment_completed_to_checkout_started_pct,
    100*(payment_completed_users/landing_users) as overall_conv_pct
FROM user_funnel;
    