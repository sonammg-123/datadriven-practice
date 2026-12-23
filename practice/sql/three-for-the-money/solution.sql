WITH first_record AS (
    SELECT metric_id, metric_value
    FROM employee_metrics
    WHERE metric_name = 'training_hours'
),
second_record AS (
    SELECT metric_id, metric_value
    FROM employee_metrics
    WHERE metric_name = 'training_hours'
),
third_record AS (
    SELECT metric_id, metric_value
    FROM employee_metrics
    WHERE metric_name = 'training_hours'
)

SELECT
    a.metric_id AS first_metric_id,
    b.metric_id AS second_metric_id,
    c.metric_id AS third_metric_id,
    a.metric_value + b.metric_value + c.metric_value AS total_hours
FROM first_record a
JOIN second_record b
    ON a.metric_id < b.metric_id
JOIN third_record c
    ON b.metric_id < c.metric_id
WHERE a.metric_value + b.metric_value + c.metric_value <= 45;
