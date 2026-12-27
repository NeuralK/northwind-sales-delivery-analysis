SELECT COUNT(*) AS total_orders FROM orders;
SELECT COUNT(*) AS total_lines FROM order_details;

SELECT
    delivery_status,
    COUNT(DISTINCT order_id) AS orders_count,
    ROUND(AVG(CASE WHEN delivery_status = 'Late' THEN delay_days END), 2) AS avg_delay_late
FROM vw_sales_analysis
GROUP BY delivery_status;
