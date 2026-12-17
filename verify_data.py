"""Check the submitted CSV data and reproduce selected results without PostgreSQL."""
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent


def hourly(filename, start, hours):
    frame = pd.read_csv(ROOT / "data" / filename, index_col=0)
    frame.index = pd.to_datetime(frame.index, utc=True)
    expected = pd.date_range(start, periods=hours, freq="h", tz="UTC")
    if not frame.index.equals(expected):
        raise ValueError(f"{filename} must contain {hours} consecutive UTC hours")
    return frame


def main():
    data = hourly("adrenalin_l01_b01_hourly.csv", "2021-01-01", 17520)
    forecast = hourly("step8_rolling_predictions.csv", "2022-01-01", 8760)
    readings = data[["active_power_kW", "temperature_C", "relative_humidity_pct"]]
    if not np.isfinite(readings.to_numpy()).all() or not np.isfinite(forecast.to_numpy()).all():
        raise ValueError("Non-finite measurement or forecast")
    power = readings.active_power_kW
    np.testing.assert_allclose(forecast.actual, power.loc[forecast.index], rtol=0, atol=1e-6)
    np.testing.assert_allclose(forecast.H24_SN168, power.shift(168).loc[forecast.index])
    mae = forecast.drop(columns="actual").sub(forecast.actual, axis=0).abs().mean()
    np.testing.assert_allclose(mae[["H24_SN168", "H24_AVG4W"]], [17.582, 17.119], atol=0.0005)
    print(f"{readings.size:,} measurements and {len(forecast):,} forecast targets verified")
    print("Day-ahead MAE (kW)", mae[["H24_SN168", "H24_AVG4W"]].round(3).to_dict())

    runs = power.ne(power.shift()).cumsum()
    flagged = power.ne(0) & power.groupby(runs).transform("size").ge(6)
    march = power.index.strftime("%Y-%m") == "2022-03"
    error = (power - power.shift(168)).abs()
    masks = [march, march & ~flagged, march & ~flagged & ~flagged.shift(168, fill_value=False)]
    np.testing.assert_equal([int(m.sum()) for m in masks], [744, 299, 131])
    values = [error[m].mean() for m in masks]
    np.testing.assert_allclose(values, [50.26, 57.86, 17.52], atol=0.005)
    print("March SN168 MAE (kW) for the three samples", np.round(values, 2))


if __name__ == "__main__":
    main()
