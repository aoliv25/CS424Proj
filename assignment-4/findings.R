parking <- read.csv("parking.csv", check.names = FALSE)
parking$Date <- as.Date(parking$Date)
time <- strptime(parking$Time, "%H:%M")
parking$Hour <- time$hour + time$min / 60
parking$Available <- parking[["Percent Available"]]
parking$Temperature <- parking[["Temperature (°F)"]]

school <- subset(parking, Location == "School")
early <- subset(school, Hour < 9)
daytime <- subset(school, Hour >= 9 & Hour < 15)
cat("School before 09:00:", nrow(early), "visits, mean", mean(early$Available), "%\n")
cat("School 09:00 to before 15:00:", nrow(daytime), "visits, mean", mean(daytime$Available), "%\n")
cat("Daytime school visits with no accessible spaces:", sum(daytime$Accessible == 0), "\n")
school_pairs <- data.frame()
for (date in unique(as.character(school$Date))) {
  first <- subset(early, Date == as.Date(date))
  later <- subset(daytime, Date == as.Date(date))
  if (nrow(first) > 0 && nrow(later) > 0) {
    school_pairs <- rbind(school_pairs, data.frame(Date = date,
      Early = mean(first$Available), Daytime = mean(later$Available)))
  }
}
cat("\nSchool dates with both periods:", nrow(school_pairs), "\n")
cat("Lower daytime:", sum(school_pairs$Daytime < school_pairs$Early),
    "Same:", sum(school_pairs$Daytime == school_pairs$Early),
    "Higher:", sum(school_pairs$Daytime > school_pairs$Early), "\n")
cat("Mean within-date change:", mean(school_pairs$Daytime - school_pairs$Early), "percentage points\n")

gym <- subset(parking, Location == "Gym" & Hour >= 15)
gym_pairs <- data.frame()
for (date in unique(as.character(gym$Date))) {
  visits <- subset(gym, Date == as.Date(date))
  visits <- visits[order(visits$Hour), ]
  if (nrow(visits) >= 2) {
    gym_pairs <- rbind(gym_pairs, data.frame(Date = date,
      FirstTime = visits$Time[1], LastTime = tail(visits$Time, 1),
      First = visits$Available[1], Last = tail(visits$Available, 1)))
  }
}
cat("\nGym dates with at least two visits from 15:00 onward:", nrow(gym_pairs), "\n")
cat("Increases:", sum(gym_pairs$Last > gym_pairs$First),
    "Unchanged:", sum(gym_pairs$Last == gym_pairs$First),
    "Decreases:", sum(gym_pairs$Last < gym_pairs$First), "\n")
cat("Mean first-to-last change:", mean(gym_pairs$Last - gym_pairs$First), "percentage points\n")
print(gym_pairs[gym_pairs$Last <= gym_pairs$First, ])

both_daytime <- subset(parking, Hour >= 9 & Hour < 15)
shared_dates <- intersect(as.character(subset(both_daytime, Location == "School")$Date),
                         as.character(subset(both_daytime, Location == "Gym")$Date))
shared <- subset(both_daytime, as.character(Date) %in% shared_dates)
cat("\nDaytime comparison restricted to dates with both lots:\n")
print(aggregate(Available ~ Date + Location, shared, mean))
print(aggregate(Available ~ Location, shared, length))
cat("\nAll daytime visits by lot (unequal sampling):\n")
print(aggregate(Available ~ Location, both_daytime, mean))
print(aggregate(Available ~ Location, both_daytime, length))

parking$Band <- ifelse(parking$Temperature >= 70, "70F and above", "Below 70F")
cat("\nTemperature groups:\n")
print(aggregate(Available ~ Location + Band, parking, mean))
print(aggregate(Available ~ Location + Band, parking, length))
cat("\nSchool warm-weather observations:\n")
print(subset(parking, Location == "School" & Temperature >= 70,
             select = c(Date, Time, Accessible, Temperature, Available)))
