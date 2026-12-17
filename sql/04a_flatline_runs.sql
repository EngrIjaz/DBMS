-- Runs of identical non-zero readings, "gaps and islands" technique
WITH p AS (
    SELECT ts, round(value::numeric, 6) AS v
    FROM energy.measurement
    WHERE series_id = :sid
),
chg AS (
    SELECT ts, v,
           CASE WHEN v IS DISTINCT FROM lag(v) OVER (ORDER BY ts)
                  OR ts - lag(ts) OVER (ORDER BY ts) <> INTERVAL '1 hour'
                THEN 1 ELSE 0 END AS new_run
    FROM p
),
grp AS (
    SELECT ts, v, sum(new_run) OVER (ORDER BY ts) AS run_id
    FROM chg
)
SELECT min(ts)            AS start_ts,
       max(ts)            AS end_ts,
       count(*)::int      AS hours,
       min(v)::float8     AS repeated_value
FROM grp
GROUP BY run_id
HAVING count(*) >= :min_hours AND min(v) <> 0
ORDER BY start_ts
