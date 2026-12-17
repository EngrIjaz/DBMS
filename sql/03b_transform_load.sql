-- Wide (staging) to long (measurement), one row per series and timestamp
INSERT INTO energy.measurement (series_id, ts, value, quality_flag)
SELECT s.series_id,
       st.ts,
       u.val,
       CASE WHEN u.val IS NULL THEN 'missing' ELSE 'ok' END
FROM energy.stg_hourly_wide AS st
CROSS JOIN LATERAL (VALUES
        ('active_power',      st.active_power_kw),
        ('temperature',       st.temperature_c),
        ('relative_humidity', st.relative_humidity_pct)
     ) AS u(var_name, val)
JOIN energy.variable AS v ON v.name = u.var_name
JOIN energy.building AS b ON b.code = 'L01_B01'
JOIN energy.series   AS s ON s.building_id = b.building_id
                         AND s.variable_id = v.variable_id
ON CONFLICT (series_id, ts) DO NOTHING;
