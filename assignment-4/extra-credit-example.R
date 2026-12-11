app <- new.env()
invisible(source("app.R", local = app))
data <- subset(app$parking, Location == "School")
for (bandwidth in c(0.5, 1.5)) {
  cat("\nSchool, all times and temperatures. Bandwidth:", bandwidth, "hours\n")
  result <- app$smooth_availability(data, bandwidth, hours = c(8, 12, 17))
  result$Available <- round(result$Available, 1)
  print(result, row.names = FALSE)
}
