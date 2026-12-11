library(shiny)
parking <- read.csv("parking.csv", check.names = FALSE)
parking$Date <- as.Date(parking$Date)
time <- strptime(parking$Time, "%H:%M")
parking$Hour <- time$hour + time$min / 60
day_names <- c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
parking$Weekday <- day_names[as.integer(format(parking$Date, "%u"))]
days <- day_names[1:6]
parking$Temperature <- as.numeric(parking[["Temperature (°F)"]])
bands <- c("69°F and below", "70°F and above")
parking$Band <- ifelse(parking$Temperature < 70, bands[1], bands[2])

# Draw one clock. Both tabs use this function so their design stays the same.
draw_clock <- function(data, location, heading = location) 
  {
  par(cex.main = 1.5, bg = "#f0f3f7", fg = "#20252b", col.main = "#20252b", col.lab = "#20252b", col.axis = "#20252b")
  visits <- data[data$Location == location, ]
  start <- ifelse(location == "School", 6, 9)
  finish <- ifelse(location == "School", 20, 21)
  step <- 2
  color <- ifelse(location == "School", "#2166ac", "#b35806")
  plot(0, 0, type = "n", xlim = c(-1.5, 1.5), ylim = c(-1.5, 1.5), asp = 1, axes = FALSE, xlab = "", ylab = "", main = heading)
  circle <- seq(-150, 150, length.out = 200) * pi / 180
  for (percent in seq(0, 100, 25)) 
    {
    radius <- 0.25 + 0.75 * percent / 100
    lines(radius * sin(circle), radius * cos(circle), col = "#aab3be")
  }
  for (hour in start:finish) 
    {
    angle <- (-150 + (hour - start) / (finish - start) * 300) * pi / 180
    if ((hour - start) %% step == 0) 
      {
      segments(0.25 * sin(angle), 0.25 * cos(angle), sin(angle), cos(angle), col = "#c3cad3")
    }
    segments(0.94 * sin(angle), 0.94 * cos(angle), sin(angle), cos(angle), col = "#626b77")
  }
  hours <- seq(start, finish, step)
  angle <- (-150 + (hours - start) / (finish - start) * 300) * pi / 180
  labels <- sprintf("%02d:00", hours)
  text(1.23 * sin(angle), 1.23 * cos(angle), labels, cex = 1.15)
  angle <- (-150 + (visits$Hour - start) / (finish - start) * 300) * pi / 180
  radius <- 0.25 + 0.75 * visits[["Percent Available"]] / 100
  key <- paste(visits$Time, visits[["Percent Available"]])
  first <- !duplicated(key)
  counts <- c()
  for (value in key[first]) 
    {
    counts <- c(counts, sum(key == value))
  }
  x <- radius[first] * sin(angle[first])
  y <- radius[first] * cos(angle[first])
  points(x, y, pch = 16, col = adjustcolor(color, alpha.f = 0.55), cex = 0.9)
  repeated <- counts > 1
  if (any(repeated)) 
    {
    text(x[repeated], y[repeated], paste0("×", counts[repeated]), pos = 4, cex = 1.0)
  }
  if (nrow(visits) == 0) text(0, 0, "No visits", cex = 1.1)
  legend("topleft", c("Rings, inner to outer:", "0%, 25%, 50%, 75%, 100%"), bty = "n", cex = 1.0)
  mtext(paste(nrow(visits), "visits"), side = 1, line = 0.3, cex = 1.1)
}

visit_table <- function(data) 
  {
  result <- data[, c("Date", "Time", "Location", "Weekday", "Accessible", "Inaccessible", "Percent Available", "Temperature (°F)")]
  result[order(result$Date, result$Time), ]
}

clock_panel <- function(id) 
  {
  div(class = "clock-panel", plotOutput(id, height = "650px"))
}

static_groups <- unique(parking[, c("Weekday", "Location", "Band")])
static_groups <- static_groups[order(match(static_groups$Band, bands), match(static_groups$Weekday, days), match(static_groups$Location, c("School", "Gym"))), ]
rownames(static_groups) <- NULL
months <- unique(format(sort(parking$Date), "%Y-%m"))
month_labels <- format(as.Date(paste0(months, "-01")), "%B %Y")

static_plots <- list()
for (band in bands) 
  {
  panels <- list()
  missing_groups <- c()
  for (day in days) 
    {
    for (location in c("School", "Gym")) {
      if (day == "Saturday" && location == "School") next
      group <- which(static_groups$Weekday == day & static_groups$Location == location & static_groups$Band == band)
      if (length(group) > 0) 
        {
        panels <- append(panels, list(clock_panel(paste0("static", group))))
      } 
      else 
        {
        missing_groups <- c(missing_groups, paste(location, day))
      }
    }
  }
  static_plots <- append(static_plots, list(h3(band)))
  if (length(missing_groups) > 0) 
    {
    static_plots <- append(static_plots, list(p("No recorded visits: ", paste(missing_groups, collapse = "; "))))
  }
  static_plots <- append(static_plots, list(div(class = "clock-grid", panels)))
}

dates <- sort(unique(parking$Date))
daily_plots <- list()
date_links <- list()
for (i in seq_along(dates)) {
  date <- dates[i]
  visits <- parking[parking$Date == date, ]
  section_id <- paste0("date", i)
  date_links <- append(date_links, list(
    tags$a(href = paste0("#", section_id), format(date, "%b %d")), " | "))
  panels <- list()
  if (any(visits$Location == "School")) {
    panels <- append(panels, list(clock_panel(paste0("daily_school", i))))
  }
  if (any(visits$Location == "Gym")) {
    panels <- append(panels, list(clock_panel(paste0("daily_gym", i))))
  }
  daily_plots <- append(daily_plots, list(
    tags$section(id = section_id,
      h3(format(date, "%A, %B %d, %Y")),
      div(class = "clock-grid", panels))))
}

ui <- fluidPage(
  tags$head(tags$link(rel = "stylesheet", href = "style.css")),
  titlePanel("Parking availability: static and interactive clocks"),
  p("Each dot is a visit. Rings, inner to outer: 0%, 25%, 50%, 75%, 100% available.", "×2 means two visits share the same time and percentage.", "School: 06:00–20:00; gym: 09:00–21:00. Angles differ between locations."),
  p("Temperature is from the nearest supplied ORD reading that day."),
  tabsetPanel(
    tabPanel("Static",
             h3("All visits"),
             div(class = "clock-grid", clock_panel("static_school"), clock_panel("static_gym")),
             h3("Visits by date"),
             p("These fixed clocks show individual dates. The links jump down the page without filtering."),
             div(date_links),
             daily_plots,
             h3("Additional weekday and temperature comparisons"),
             p("Below: the same clocks grouped by weekday and temperature. Scroll to compare subsets."),
             static_plots
    ),
    tabPanel("Interactive",
             h3("Explore visits by date"),
             p("Choose a month, then click a day to see its clocks and exact observations."),
             selectInput("calendar_month", "Month", choices = setNames(months, month_labels)),
             uiOutput("calendar_grid"),
             h3(textOutput("calendar_selection", inline = TRUE)),
             textOutput("calendar_empty"),
             div(class = "clock-grid", uiOutput("calendar_panels", style = "display:contents;")),
             tags$details(class = "observation-dropdown",
               tags$summary("Click to expand observation table"),
               tableOutput("calendar_table"))
    )
  )
)

server <- function(input, output, session) {
  calendar_date <- reactiveVal(min(parking$Date))
  observeEvent(input$calendar_day, 
               {
    date <- as.Date(input$calendar_day, format = "%Y-%m-%d")
    if (!is.na(date)) calendar_date(date)
  })
  observeEvent(input$calendar_month, 
               {
    if (format(calendar_date(), "%Y-%m") != input$calendar_month) 
      {
      calendar_date(min(parking$Date[format(parking$Date, "%Y-%m") == input$calendar_month]))
    }
  })
  calendar_visits <- reactive(parking[parking$Date == calendar_date(), ])
  output$calendar_grid <- renderUI({
    req(input$calendar_month)
    first <- as.Date(paste0(input$calendar_month, "-01"))
    next_month <- seq(first, by = "month", length.out = 2)[2]
    dates <- seq(first, next_month - 1, by = "day")
    offset <- as.integer(format(first, "%u")) - 1
    cells <- list()
    for (day in c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")) 
      {
      cells <- append(cells, list(div(class = "calendar-heading", day)))
    }
    if (offset > 0) 
      {
      for (i in 1:offset) cells <- append(cells, list(div()))
    }
    for (i in seq_along(dates)) 
      {
      date <- dates[i]
      visits <- parking[parking$Date == date, ]
      school_n <- sum(visits$Location == "School")
      gym_n <- sum(visits$Location == "Gym")
      label <- if (nrow(visits)) paste("School:", school_n, "| Gym:", gym_n) else "No visits"
      button <- tags$button(
        type = "button", class = if (nrow(visits)) "calendar-day" else "calendar-day no-visits",
        `aria-pressed` = if (date == calendar_date()) "true" else "false",
        `aria-label` = paste(format(date, "%B %d, %Y"), label),
        onclick = sprintf("Shiny.setInputValue('calendar_day', '%s', {priority: 'event'});", date),
        span(class = "calendar-number", format(date, "%d")),
        span(class = "calendar-count", label))
      cells <- c(cells, list(button))
    }
    div(class = "parking-calendar", cells)
  })
  output$calendar_selection <- renderText(format(calendar_date(), "%A, %B %d, %Y"))
  output$calendar_empty <- renderText({
    if (!nrow(calendar_visits())) "No parking observations were recorded on this date."
  })
  output$calendar_panels <- renderUI({
    data <- calendar_visits()
    tagList(if (any(data$Location == "School")) clock_panel("calendar_school"),
            if (any(data$Location == "Gym")) clock_panel("calendar_gym"))
  })
  output$calendar_school <- renderPlot({
    par(mar = c(2, 1, 3, 1))
    draw_clock(calendar_visits(), "School")
  })
  output$calendar_gym <- renderPlot({
    par(mar = c(2, 1, 3, 1))
    draw_clock(calendar_visits(), "Gym")
  })
  output$calendar_table <- renderTable(visit_table(calendar_visits()), striped = TRUE)
  output$static_school <- renderPlot({
    par(mar = c(2, 1, 3, 1))
    draw_clock(parking, "School")
  })
  output$static_gym <- renderPlot({
    par(mar = c(2, 1, 3, 1))
    draw_clock(parking, "Gym")
  })
  for (i in seq_len(nrow(static_groups))) 
    {
    local({
      group <- static_groups[i, ]
      id <- paste0("static", i)
      output[[id]] <- renderPlot({
        par(mar = c(2, 1, 3, 1))
        data <- parking[parking$Weekday == group$Weekday & parking$Band == group$Band, ]
        draw_clock(data, group$Location, paste(group$Location, "—", group$Weekday)
                   )
      })
    })
  }
  for (i in seq_along(dates)) {
    local({
      date <- dates[i]
      visits <- parking[parking$Date == date, ]
      school_id <- paste0("daily_school", i)
      gym_id <- paste0("daily_gym", i)
      output[[school_id]] <- renderPlot({
        par(mar = c(2, 1, 3, 1))
        draw_clock(visits, "School")
      })
      output[[gym_id]] <- renderPlot({
        par(mar = c(2, 1, 3, 1))
        draw_clock(visits, "Gym")
      })
    })
  }
}

shinyApp(ui, server)

previous_ui <- ui
previous_server <- server
parking$Visit <- seq_len(nrow(parking))

comparison_clock <- function(data, location, date, label, color, selected) {
  heading <- paste(label, format(date, "%b %d, %Y"))
  if (nrow(data) == 0) {
    par(bg = "#f0f3f7", mar = c(2, 1, 3, 1))
    plot.new()
    title(main = heading)
    text(0.5, 0.5, "No visits match this date and filters.", cex = 1.1)
    return(invisible(NULL))
  }
  par(mar = c(3, 1, 3, 1))
  draw_clock(data, location, heading)
  start <- ifelse(location == "School", 6, 9)
  finish <- ifelse(location == "School", 20, 21)
  angle <- (-150 + (data$Hour - start) / (finish - start) * 300) * pi / 180
  radius <- 0.25 + 0.75 * data[["Percent Available"]] / 100
  points(radius * sin(angle), radius * cos(angle), pch = 16,
         col = adjustcolor(color, alpha.f = 0.8), cex = 0.9)
  picked <- data$Visit %in% selected
  if (any(picked)) {
    points(radius[picked] * sin(angle[picked]), radius[picked] * cos(angle[picked]),
           pch = 1, col = "black", cex = 1.5, lwd = 2)
  }
  for (percent in seq(0, 100, 25)) {
    radius <- 0.25 + 0.75 * percent / 100
    text(0.04, radius, paste0(percent, "%"), pos = 4, cex = 0.9)
  }
  mtext(paste("Average available:", round(mean(data[["Percent Available"]]), 1), "%"),
        side = 1, line = 1.5, cex = 1)
}

ui <- fluidPage(
  tags$head(tags$link(rel = "stylesheet", href = "style.css")),
  titlePanel("Parking availability"),
      fluidRow(
        column(4, selectInput("compare_location", "Location", c("School", "Gym"))),
        column(4, selectInput("compare_period", "Time of day",
          c("All times", "Before 09:00", "09:00 to 15:00", "15:00 and later"))),
        column(4, selectInput("compare_band", "Temperature",
          c("All temperatures", "Below 70°F", "70°F and above")))
      ),
      h3("Choose two dates"),
      fluidRow(
        column(3, selectInput("compare_month", "Month",
          choices = setNames(months, month_labels), selected = "2026-10")),
        column(9, radioButtons("compare_slot", "Select A or B, then click a calendar day:",
          choices = c("Date A" = "A", "Date B" = "B"), inline = TRUE))
      ),
      strong(textOutput("compare_dates")),
      uiOutput("compare_calendar"),
      h3("Compare availability by time"),
      p("Each dot is a visit. Available = usable empty spaces ÷ lot capacity."),
      p("The clock gap is outside the shown hours, not missing data."),
      div(class = "clock-grid", clock_panel("compare_clock_a"), clock_panel("compare_clock_b")),
      h3("Temperature and availability"),
      plotOutput("compare_temperature", height = "450px"),
      tags$details(class = "observation-dropdown",
        tags$summary("Exact observations (A and B)"),
        tableOutput("compare_table"))
)

server <- function(input, output, session) {
  previous_server(input, output, session)
  date_a <- reactiveVal(as.Date("2026-10-22"))
  date_b <- reactiveVal(as.Date("2026-10-23"))
  selected_visit <- reactiveVal(NULL)

  filtered <- reactive({
    req(input$compare_location, input$compare_period, input$compare_band)
    data <- parking[parking$Location == input$compare_location, ]
    if (input$compare_period == "Before 09:00") data <- data[data$Hour < 9, ]
    if (input$compare_period == "09:00 to 15:00") data <- data[data$Hour >= 9 & data$Hour < 15, ]
    if (input$compare_period == "15:00 and later") data <- data[data$Hour >= 15, ]
    if (input$compare_band == "Below 70°F") data <- data[data$Temperature < 70, ]
    if (input$compare_band == "70°F and above") data <- data[data$Temperature >= 70, ]
    data
  })
  visits_a <- reactive(filtered()[filtered()$Date == date_a(), ])
  visits_b <- reactive(filtered()[filtered()$Date == date_b(), ])

  observeEvent(input$compare_day, {
    date <- as.Date(input$compare_day)
    if (input$compare_slot == "A") date_a(date) else date_b(date)
    selected_visit(NULL)
  })
  observeEvent(filtered(), {
    if (length(selected_visit()) > 0 && !selected_visit() %in% filtered()$Visit) selected_visit(NULL)
  })



  output$compare_dates <- renderText({
    paste("A:", format(date_a(), "%b %d, %Y"), "| B:", format(date_b(), "%b %d, %Y"))
  })
  output$compare_calendar <- renderUI({
    req(input$compare_month)
    first <- as.Date(paste0(input$compare_month, "-01"))
    last <- seq(first, by = "month", length.out = 2)[2] - 1
    dates <- seq(first, last, by = "day")
    offset <- as.integer(format(first, "%u")) - 1
    cells <- lapply(c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"), function(day) {
      div(class = "calendar-heading", day)
    })
    if (offset > 0) for (i in 1:offset) cells <- append(cells, list(div()))
    for (i in seq_along(dates)) {
      date <- dates[i]
      count <- sum(filtered()$Date == date)
      recorded <- sum(parking$Date == date & parking$Location == input$compare_location)
      label <- if (count > 0) paste(count, "visits") else if (recorded > 0) "Filtered out" else "No visits"
      mark <- paste0(if (date == date_a()) " A" else "", if (date == date_b()) " B" else "")
      class <- if (date == date_a() && date == date_b()) "date-both" else if (date == date_a()) "date-a" else if (date == date_b()) "date-b" else ""
      button <- tags$button(type = "button", class = paste("calendar-day", class),
        disabled = if (count == 0) "disabled" else NULL,
        `aria-label` = paste(format(date, "%b %d, %Y"), label, mark),
        onclick = sprintf("Shiny.setInputValue('compare_day', '%s', {priority: 'event'});", date),
        span(class = "calendar-number", paste0(format(date, "%d"), mark)),
        span(class = "calendar-count", label))
      cells <- append(cells, list(button))
    }
    div(class = "parking-calendar", cells)
  })

  output$compare_clock_a <- renderPlot({
    comparison_clock(visits_a(), input$compare_location, date_a(), "A:", "#2166ac", selected_visit())
  })
  output$compare_clock_b <- renderPlot({
    comparison_clock(visits_b(), input$compare_location, date_b(), "B:", "#2166ac", selected_visit())
  })
  output$compare_temperature <- renderPlot({
    data <- filtered()
    par(mar = c(4, 4, 1, 1), cex = 1.15, bg = "white")
    plot(data$Temperature, data[["Percent Available"]], type = "n",
         xlim = range(parking$Temperature) + c(-2, 2), ylim = c(0, 100),
         xlab = "Temperature (°F)", ylab = "Available spaces (%)")
    abline(h = seq(0, 100, 25), col = "#e0e5eb")
    if (!nrow(data)) {
      text(mean(range(parking$Temperature)), 50, "No visits match these filters.")
    } else {
      color <- ifelse(data$Date == date_a() | data$Date == date_b(), "#2166ac", "#939da8")
      order <- order(data$Date == date_a() | data$Date == date_b())
      points(data$Temperature[order], data[["Percent Available"]][order], pch = 16,
             col = adjustcolor(color[order], alpha.f = 0.75), cex = 1.1)
      selected <- data[data$Visit %in% selected_visit(), ]
      points(selected$Temperature, selected[["Percent Available"]], pch = 1, cex = 1.7, lwd = 2)
    }
    legend("topright", c("Selected dates", "Other dates"),
           col = c("#2166ac", "#939da8"), pch = 16, bty = "n")
  })

  output$compare_table <- renderTable({
    data <- filtered()
    visit_table(data[data$Date == date_a() | data$Date == date_b(), ])
    result <- visit_table(data[data$Date == date_a() | data$Date == date_b(), ])
    result$Date <- format(result$Date, "%Y-%m-%d")
    result
  }, striped = TRUE, rownames = FALSE)
}

if (capabilities("aqua")) options(bitmapType = "quartz")
shinyApp(ui, server)

smooth_availability <- function(data, bandwidth, hours = NULL) {
  if (!nrow(data)) return(data.frame(Hour = numeric(), Available = numeric(), Visits = integer(), Dates = integer()))
  if (is.null(hours)) hours <- seq(min(data$Hour), max(data$Hour), length.out = 150)
  result <- data.frame(Hour = hours, Available = NA_real_, Visits = 0L, Dates = 0L)
  for (i in seq_along(hours)) {
    nearby <- abs(data$Hour - hours[i]) <= bandwidth
    result$Visits[i] <- sum(nearby)
    result$Dates[i] <- length(unique(data$Date[nearby]))
    if (result$Visits[i] >= 3 && result$Dates[i] >= 2 &&
        hours[i] >= min(data$Hour) && hours[i] <= max(data$Hour)) {
      weights <- dnorm((data$Hour - hours[i]) / bandwidth)
      result$Available[i] <- weighted.mean(data[["Percent Available"]], weights)
    }
  }
  result
}

analytics_server <- server
ui <- tagList(ui, fluidPage(
  h3("Smoothed daily pattern"),
  sliderInput("bandwidth", "Smoothing bandwidth (hours)", min = 0.25, max = 2,
              value = 0.75, step = 0.25, width = "450px"),
  p("Larger bandwidth gives a smoother curve. Grey dots are visits; gaps in the curve mean limited nearby data."),
  plotOutput("smoothed_plot", height = "400px")
))

server <- function(input, output, session) {
  analytics_server(input, output, session)
  analytics_data <- reactive({
    req(input$compare_location, input$compare_period, input$compare_band)
    data <- parking[parking$Location == input$compare_location, ]
    if (input$compare_period == "Before 09:00") data <- data[data$Hour < 9, ]
    if (input$compare_period %in% c("09:00 to 15:00", "09:00 to before 15:00")) data <- data[data$Hour >= 9 & data$Hour < 15, ]
    if (input$compare_period == "15:00 and later") data <- data[data$Hour >= 15, ]
    if (input$compare_band == "Below 70°F") data <- data[data$Temperature < 70, ]
    if (input$compare_band == "70°F and above") data <- data[data$Temperature >= 70, ]
    data
  })
  output$smoothed_plot <- renderPlot({
    data <- analytics_data()
    req(input$bandwidth)
    start <- ifelse(input$compare_location == "School", 6, 9)
    finish <- ifelse(input$compare_location == "School", 20, 21)
    par(mar = c(4, 4, 1, 1), cex = 1.15, bg = "white")
    plot(data$Hour, data[["Percent Available"]], type = "n", xaxt = "n",
         xlim = c(start, finish), ylim = c(0, 100),
         xlab = "Time of day", ylab = "Available spaces (%)")
    axis(1, at = seq(start, finish, 2), labels = sprintf("%02d:00", seq(start, finish, 2)))
    abline(h = seq(0, 100, 25), col = "#e0e5eb")
    if (!nrow(data)) {
      text((start + finish) / 2, 50, "No visits match these filters.")
    } else {
      points(data$Hour, data[["Percent Available"]], pch = 16, col = "#a4aeb8")
      curve <- smooth_availability(data, input$bandwidth)
      lines(curve$Hour, curve$Available, col = "#2166ac", lwd = 3)
      if (all(is.na(curve$Available))) text((start + finish) / 2, 95, "Not enough nearby visits for a curve.")
    }
  })
}

shinyApp(ui, server)
