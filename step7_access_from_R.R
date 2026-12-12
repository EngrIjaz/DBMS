# Step 7: access the PostgreSQL time-series database from R
use_db <- TRUE
for (pkg in c("DBI", "RPostgres")) {
  if (!requireNamespace(pkg, quietly = TRUE)) try(install.packages(pkg), silent = TRUE)
  if (!requireNamespace(pkg, quietly = TRUE)) use_db <- FALSE
}

if (use_db) {
  pw <- if (requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
    rstudioapi::askForPassword("Password of ts_user")
  } else {
    readline("Password of ts_user: ")
  }
  con <- DBI::dbConnect(RPostgres::Postgres(), host = "localhost", port = 5432,
                        dbname = "timeseries_db", user = "ts_user", password = pw)
  DBI::dbExecute(con, "SET TIME ZONE 'UTC'")
  daily <- DBI::dbGetQuery(con, "SELECT day, mean_value, n_flagged::int AS n_flagged
                                 FROM energy.mv_daily_summary WHERE variable = 'active_power' ORDER BY day")
  acc <- DBI::dbGetQuery(con, "SELECT model, horizon_hours, mae_kw, rmse_kw
                               FROM energy.v_forecast_accuracy ORDER BY horizon_hours, mae_kw")
  DBI::dbDisconnect(con)
  cat("Read from PostgreSQL:", nrow(daily), "days and", nrow(acc), "forecast runs\n")
} else {
  message("RPostgres is not available: reading the CSV files exported by the notebook instead")
  daily <- read.csv("figures/data/step7_daily_power.csv")
  acc   <- read.csv("figures/data/step7_accuracy.csv")
}
daily$day <- as.Date(daily$day)

print(summary(daily$mean_value))
cat("Days with flagged hours:", sum(daily$n_flagged > 0), "\n")
print(acc)

png("figures/07_daily_power_R.png", width = 1800, height = 700, res = 150)
plot(daily$day, daily$mean_value, type = "l", col = "#183153", xlab = "", ylab = "daily mean power (kW)",
     main = "Daily mean power (from the database)")
bad <- daily$n_flagged > 0
points(daily$day[bad], daily$mean_value[bad], pch = 16, cex = 0.7, col = "#E8943A")
legend("topleft", legend = c("daily mean", "day with flagged hours"), col = c("#183153", "#E8943A"),
       lty = c(1, NA), pch = c(NA, 16), bty = "n")
dev.off()

d24 <- acc[acc$horizon_hours == 24, ]
d24 <- d24[order(d24$mae_kw, decreasing = TRUE), ]
png("figures/07_forecast_accuracy_R.png", width = 1500, height = 700, res = 150)
par(mar = c(4, 9, 3, 1))
barplot(d24$mae_kw, names.arg = d24$model, horiz = TRUE, las = 1,
        col = ifelse(grepl("^GB", d24$model), "#17806F", "#9AA5B1"),
        xlab = "MAE (kW), day-ahead forecasts, 2022", main = "Forecast accuracy (from the database)")
dev.off()
cat("Charts written: figures/07_daily_power_R.png and figures/07_forecast_accuracy_R.png\n")
