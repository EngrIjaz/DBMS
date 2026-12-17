-- Staging area: raw wide-format rows copied from the CSV file
CREATE TABLE IF NOT EXISTS energy.stg_hourly_wide (
    ts                    TIMESTAMPTZ PRIMARY KEY,
    active_power_kw       DOUBLE PRECISION,
    temperature_c         DOUBLE PRECISION,
    relative_humidity_pct DOUBLE PRECISION
);
COMMENT ON TABLE energy.stg_hourly_wide IS 'Staging area: raw wide-format rows copied from the CSV file';
