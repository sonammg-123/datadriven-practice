/* dag.yml
dag: the_timecard
schedule: nightly

tasks:
  punches_history:
    materialized: incremental
    unique_key: punch_id
    depends_on: [punches]

  timecard_edits_history:
    materialized: incremental
    unique_key: edit_id
    depends_on: [timecard_edits]

  staff_history:
    materialized: snapshot
    unique_key: employee_id
    strategy: timestamp
    updated_at: _loaded_at
    depends_on: [staff]

  timecards:
    materialized: table
    depends_on:
      - punches_history
      - timecard_edits_history
      - staff_history
*/

-- each file is 1 SELECT, built into a table of the file's name; dag.yml says what it runs after

-- task: punches_history
SELECT * FROM punches;

-- task: timecard_edits_history
SELECT * FROM timecard_edits;

-- task: staff_history
SELECT * FROM staff;

-- task: timecards
WITH st AS (
  SELECT employee_id, badge, CAST(hourly_rate AS DOUBLE) AS hourly_rate,
         ROW_NUMBER() OVER (PARTITION BY badge
                            ORDER BY rate_from DESC, _loaded_at DESC) AS rn
  FROM staff_history
  WHERE pay_type = 'hourly'
),
p0 AS (
  SELECT DISTINCT TRIM(badge) AS badge, UPPER(TRIM(direction)) AS direction,
    CASE WHEN punched_at LIKE '%/%' THEN CAST(SUBSTR(punched_at,7,4) AS INTEGER)
         ELSE CAST(SUBSTR(punched_at,1,4) AS INTEGER) END AS y,
    CASE WHEN punched_at LIKE '%/%' THEN CAST(SUBSTR(punched_at,1,2) AS INTEGER)
         ELSE CAST(SUBSTR(punched_at,6,2) AS INTEGER) END AS mo,
    CASE WHEN punched_at LIKE '%/%' THEN CAST(SUBSTR(punched_at,4,2) AS INTEGER)
         ELSE CAST(SUBSTR(punched_at,9,2) AS INTEGER) END AS d,
    CAST(SUBSTR(punched_at,12,2) AS INTEGER) AS hh,
    CAST(SUBSTR(punched_at,15,2) AS INTEGER) AS mi,
    CASE WHEN punched_at LIKE '%/%' THEN SUBSTR(punched_at,18,2) ELSE '' END AS ap
  FROM punches_history
),
p1 AS (
  SELECT badge, direction,
    (365*a + FLOOR(a/4.0) - FLOOR(a/100.0) + FLOOR(a/400.0)
       + FLOOR((153*(mm-3)+2)/5.0) + d) * 1440
    + (CASE WHEN ap = '' THEN hh
            ELSE (hh - 12*FLOOR(hh/12.0)) + (CASE WHEN ap='PM' THEN 12 ELSE 0 END) END) * 60
    + mi AS mins
  FROM (
    SELECT *, CASE WHEN mo<=2 THEN y-1 ELSE y END AS a,
              CASE WHEN mo<=2 THEN mo+12 ELSE mo END AS mm
    FROM p0
  ) q
),
j AS (
  SELECT s.employee_id, p.direction, p.mins, s.hourly_rate
  FROM p1 p JOIN st s ON s.badge = p.badge AND s.rn = 1
),
x AS (
  SELECT employee_id, direction, mins, hourly_rate,
         LEAD(direction) OVER (PARTITION BY employee_id ORDER BY mins) AS next_dir,
         LEAD(mins)      OVER (PARTITION BY employee_id ORDER BY mins) AS next_mins,
         LAG(direction)  OVER (PARTITION BY employee_id ORDER BY mins) AS prev_dir
  FROM j
),
y AS (
  SELECT employee_id, direction, hourly_rate,
    FLOOR(mins/1440.0) AS dn,
    CASE WHEN direction='IN' AND next_dir='OUT' THEN FLOOR(mins/1440.0) END AS pdn,
    FLOOR(mins/1440.0) - ((FLOOR(mins/1440.0) - 740241)
      - 7*FLOOR((FLOOR(mins/1440.0) - 740241)/7.0)) AS wk,
    CASE WHEN direction='IN' AND next_dir='OUT'
         THEN (next_mins - mins)/60.0 END AS hrs,
    CASE WHEN (direction='IN' AND next_dir='OUT')
           OR (direction='OUT' AND prev_dir='IN') THEN 0 ELSE 1 END AS unpaired
  FROM x
),
agg AS (
  SELECT employee_id, wk,
    COUNT(DISTINCT pdn) AS days_worked,
    COALESCE(SUM(hrs),0) AS hrs,
    SUM(unpaired) AS unpaired_punches,
    MAX(hourly_rate) AS hourly_rate
  FROM y GROUP BY employee_id, wk
),
g1 AS (
  SELECT *, wk + 1721119 + 32044 AS a FROM agg
),
g2 AS (
  SELECT *, FLOOR((4*a+3)/146097.0) AS b FROM g1
),
g3 AS (
  SELECT *, a - FLOOR(146097*b/4.0) AS c FROM g2
),
g4 AS (
  SELECT *, FLOOR((4*c+3)/1461.0) AS dd FROM g3
),
g5 AS (
  SELECT *, c - FLOOR(1461*dd/4.0) AS e FROM g4
),
g6 AS (
  SELECT *, FLOOR((5*e+2)/153.0) AS m FROM g5
)
SELECT employee_id,
  CAST(CAST(100*b + dd - 4800 + FLOOR(m/10.0) AS INTEGER) AS VARCHAR) || '-' ||
  LPAD(CAST(CAST(m + 3 - 12*FLOOR(m/10.0) AS INTEGER) AS VARCHAR), 2, '0') || '-' ||
  LPAD(CAST(CAST(e - FLOOR((153*m+2)/5.0) + 1 AS INTEGER) AS VARCHAR), 2, '0') AS week_start,
  days_worked,
  ROUND(hrs, 2) AS hours_worked,
  ROUND(CASE WHEN hrs > 40 THEN hrs - 40 ELSE 0 END, 2) AS overtime_hours,
  unpaired_punches,
  hourly_rate
FROM g6;
