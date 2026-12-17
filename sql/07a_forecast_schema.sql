-- Forecast results: models, runs and predicted values
CREATE TABLE IF NOT EXISTS energy.forecast_model (
    model_id    SMALLINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name        TEXT NOT NULL UNIQUE,
    family      TEXT NOT NULL,
    description TEXT
);

CREATE TABLE IF NOT EXISTS energy.forecast_run (
    run_id        INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    model_id      SMALLINT NOT NULL REFERENCES energy.forecast_model(model_id),
    series_id     INTEGER  NOT NULL REFERENCES energy.series(series_id),
    horizon_hours INTEGER  NOT NULL CHECK (horizon_hours > 0),
    test_start    TIMESTAMPTZ NOT NULL,
    test_end      TIMESTAMPTZ NOT NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    notes         TEXT,
    UNIQUE (model_id, series_id, horizon_hours),
    CHECK (test_end > test_start)
);

CREATE TABLE IF NOT EXISTS energy.forecast_value (
    run_id    INTEGER NOT NULL REFERENCES energy.forecast_run(run_id) ON DELETE CASCADE,
    ts        TIMESTAMPTZ NOT NULL,
    predicted DOUBLE PRECISION NOT NULL,
    PRIMARY KEY (run_id, ts)
);

CREATE OR REPLACE VIEW energy.v_forecast_accuracy AS
SELECT r.run_id,
       m.name   AS model,
       m.family AS family,
       r.horizon_hours,
       count(*)::int                          AS n_hours,
       avg(abs(a.value - f.predicted))        AS mae_kw,
       sqrt(avg((a.value - f.predicted) ^ 2)) AS rmse_kw
FROM energy.forecast_value f
JOIN energy.forecast_run   r ON r.run_id = f.run_id
JOIN energy.forecast_model m ON m.model_id = r.model_id
JOIN energy.measurement    a ON a.series_id = r.series_id AND a.ts = f.ts
GROUP BY r.run_id, m.name, m.family, r.horizon_hours;
