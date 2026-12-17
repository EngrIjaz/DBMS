-- Time-series database schema (PostgreSQL)
CREATE SCHEMA IF NOT EXISTS energy;

CREATE TABLE IF NOT EXISTS energy.building (
    building_id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code           TEXT NOT NULL UNIQUE,
    name           TEXT,
    source_dataset TEXT NOT NULL,
    timezone       TEXT NOT NULL DEFAULT 'UTC',
    notes          TEXT
);

CREATE TABLE IF NOT EXISTS energy.variable (
    variable_id    SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name           TEXT NOT NULL UNIQUE,
    unit           TEXT NOT NULL,
    description    TEXT
);

CREATE TABLE IF NOT EXISTS energy.quality_flag (
    flag_code      TEXT PRIMARY KEY,
    description    TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS energy.series (
    series_id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    building_id       INTEGER  NOT NULL REFERENCES energy.building(building_id) ON DELETE CASCADE,
    variable_id       SMALLINT NOT NULL REFERENCES energy.variable(variable_id),
    sampling_interval INTERVAL NOT NULL DEFAULT INTERVAL '1 hour',
    UNIQUE (building_id, variable_id)
);

CREATE TABLE IF NOT EXISTS energy.measurement (
    series_id      INTEGER NOT NULL REFERENCES energy.series(series_id) ON DELETE CASCADE,
    ts             TIMESTAMPTZ NOT NULL,
    value          DOUBLE PRECISION,
    quality_flag   TEXT NOT NULL DEFAULT 'ok' REFERENCES energy.quality_flag(flag_code),
    PRIMARY KEY (series_id, ts)
);

CREATE TABLE IF NOT EXISTS energy.data_quality_event (
    event_id       INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    series_id      INTEGER NOT NULL REFERENCES energy.series(series_id) ON DELETE CASCADE,
    event_type     TEXT NOT NULL REFERENCES energy.quality_flag(flag_code),
    start_ts       TIMESTAMPTZ NOT NULL,
    end_ts         TIMESTAMPTZ NOT NULL,
    hours          INTEGER NOT NULL CHECK (hours > 0),
    repeated_value DOUBLE PRECISION,
    note           TEXT,
    CHECK (end_ts >= start_ts)
);

COMMENT ON TABLE energy.measurement IS 'Long-format time-series values: one row per series and timestamp';
COMMENT ON TABLE energy.series IS 'One time series = one variable measured in one building';
COMMENT ON TABLE energy.data_quality_event IS 'Periods with a data-quality problem, for example repeated readings';
