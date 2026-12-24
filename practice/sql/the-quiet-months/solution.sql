WITH monthly_revenue AS (
    SELECT
        user_id,
        DATE_TRUNC('MONTH', transaction_date) AS month_start,
        SUM(total_amount) AS revenue
    FROM transactions
    GROUP BY
        user_id,
        DATE_TRUNC('MONTH', transaction_date)
)

SELECT
    current_month.user_id,
    YEAR(current_month.month_start) AS revenue_year,
    MONTH(current_month.month_start) AS revenue_month,
    current_month.revenue,
    current_month.revenue - COALESCE(previous_month.revenue, 0)
        AS revenue_change
FROM monthly_revenue current_month
LEFT JOIN monthly_revenue previous_month
    ON current_month.user_id = previous_month.user_id
    AND previous_month.month_start =
        ADD_MONTHS(current_month.month_start, -1)
ORDER BY
    current_month.user_id,
    revenue_year,
    revenue_month;
