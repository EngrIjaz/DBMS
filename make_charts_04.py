"""Draw the Step 4 charts from figures/data/*.csv. Run as a separate process."""
import faulthandler
faulthandler.enable()
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

D = "figures/data/"

m = pd.read_csv(D + "monthly.csv")
fig, ax = plt.subplots(figsize=(9, 3.8))
x = m["month"].to_numpy()
ax.bar(x - 0.2, m["mean_2021"].to_numpy(), width=0.4, color="#9AA5B1", label="2021")
ax.bar(x + 0.2, m["mean_2022"].to_numpy(), width=0.4, color="#17806F", label="2022")
ax.set_xticks(x); ax.set_xlabel("month"); ax.set_ylabel("mean power (kW)")
ax.set_title("Mean hourly power by month"); ax.legend(frameon=False)
fig.tight_layout(); fig.savefig("figures/04_monthly_mean_power.png", dpi=150); plt.close(fig)
print("written: 04_monthly_mean_power.png")

p = pd.read_csv(D + "profile.csv")
fig, ax = plt.subplots(figsize=(9, 3.8))
ax.plot(p["hour"].to_numpy(), p["weekday"].to_numpy(), color="#17806F", label="weekday")
ax.plot(p["hour"].to_numpy(), p["weekend"].to_numpy(), color="#E8943A", label="weekend")
ax.set_xlabel("hour of day (UTC)"); ax.set_ylabel("mean power (kW)")
ax.set_title("Daily profile: weekday vs weekend"); ax.legend(frameon=False)
fig.tight_layout(); fig.savefig("figures/04_daily_profile.png", dpi=150); plt.close(fig)
print("written: 04_daily_profile.png")

a = pd.read_csv(D + "moving_avg.csv", parse_dates=["ts"])
fig, ax = plt.subplots(figsize=(10, 3.8))
t = a["ts"].to_numpy()
ax.plot(t, a["value"].to_numpy(), lw=1, color="#C7CED6", label="hourly")
ax.plot(t, a["ma_24h"].to_numpy(), lw=1.2, color="#17806F", label="24-hour average")
ax.plot(t, a["ma_168h"].to_numpy(), lw=1.2, color="#E8943A", label="168-hour average")
ax.set_ylabel("kW"); ax.legend(frameon=False)
ax.set_title("Hourly power with 24-hour and 168-hour moving averages (January 2022)")
fig.tight_layout(); fig.savefig("figures/04_moving_averages.png", dpi=150); plt.close(fig)
print("written: 04_moving_averages.png")

r = pd.read_csv(D + "march_flags.csv", parse_dates=["ts"])
fl = r[r["quality_flag"] == "flatline"]
fig, ax = plt.subplots(figsize=(10, 3.8))
ax.plot(r["ts"].to_numpy(), r["value"].to_numpy(), color="#183153", lw=0.8, label="all hours")
ax.scatter(fl["ts"].to_numpy(), fl["value"].to_numpy(), s=8, color="#E8943A", label="flagged 'flatline' in the database", zorder=3)
ax.set_ylabel("kW"); ax.set_title("Active power, 21 Feb to 24 Mar 2022"); ax.legend(frameon=False)
fig.tight_layout(); fig.savefig("figures/04_flatline_from_db.png", dpi=150); plt.close(fig)
print("written: 04_flatline_from_db.png")
