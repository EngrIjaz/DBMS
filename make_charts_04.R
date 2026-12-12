# Step 4 charts with base R (no extra packages needed). Run from the project folder.
d <- "figures/data/"

m <- read.csv(paste0(d, "monthly.csv"))
png("figures/04_monthly_mean_power_R.png", width = 1500, height = 650, res = 150)
barplot(rbind(m$mean_2021, m$mean_2022), beside = TRUE, names.arg = m$month,
        col = c("#9AA5B1", "#17806F"), xlab = "month", ylab = "mean power (kW)",
        main = "Mean hourly power by month", legend.text = c("2021", "2022"))
dev.off()

p <- read.csv(paste0(d, "profile.csv"))
png("figures/04_daily_profile_R.png", width = 1500, height = 650, res = 150)
plot(p$hour, p$weekday, type = "l", col = "#17806F", lwd = 2, ylim = range(p$weekday, p$weekend),
     xlab = "hour of day (UTC)", ylab = "mean power (kW)", main = "Daily profile: weekday vs weekend")
lines(p$hour, p$weekend, col = "#E8943A", lwd = 2)
legend("bottomright", legend = c("weekday", "weekend"), col = c("#17806F", "#E8943A"), lwd = 2, bty = "n")
dev.off()

a <- read.csv(paste0(d, "moving_avg.csv"))
a$ts <- as.POSIXct(a$ts, tz = "UTC")
png("figures/04_moving_averages_R.png", width = 1600, height = 650, res = 150)
plot(a$ts, a$value, type = "l", col = "grey75", xlab = "", ylab = "kW",
     main = "Hourly power with 24-hour and 168-hour moving averages (January 2022)")
lines(a$ts, a$ma_24h, col = "#17806F", lwd = 2)
lines(a$ts, a$ma_168h, col = "#E8943A", lwd = 2)
legend("topright", legend = c("hourly", "24-hour average", "168-hour average"),
       col = c("grey75", "#17806F", "#E8943A"), lwd = 2, bty = "n")
dev.off()

r <- read.csv(paste0(d, "march_flags.csv"))
r$ts <- as.POSIXct(r$ts, tz = "UTC")
png("figures/04_flatline_from_db_R.png", width = 1600, height = 650, res = 150)
plot(r$ts, r$value, type = "l", col = "#183153", xlab = "", ylab = "kW",
     main = "Active power, 21 Feb to 24 Mar 2022")
fl <- r[r$quality_flag == "flatline", ]
points(fl$ts, fl$value, pch = 16, cex = 0.5, col = "#E8943A")
legend("topleft", legend = c("all hours", "flagged flatline"), col = c("#183153", "#E8943A"),
       lty = c(1, NA), pch = c(NA, 16), bty = "n")
dev.off()
cat("R charts written to the figures folder\n")
