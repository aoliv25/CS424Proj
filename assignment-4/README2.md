## Running App
Using RStudio write in console:
`install.packages("shiny)"`

Using the 424Assignment4, make sure all files are there: `app.R`, `parking.csv`, `www`.

Next click run App or write in console: `shiny::runApp(".")`

## Task 1
I extended my Assignment 3 app. This interface combines a calendar, 2 parking clocks for comparision, a temperature scatterplot, and a table with the observations.

The user select Date A and Date B, this then displays the clocks for each date. The clocks compare the parking availability on the two dates Selected. The School clock uses a 6:00 - 20:00 scale and the gym uses a 9:00 - 21:00. This was done in order to reduce clutter and removed unused space. The gap in the clock is outside of the observations.

The temperature plot shows temperature against percentage available. Blue points represent the availability during  the selected dates, while graay points represent other dates. Selecting a date updates the highlighted dates. Location, time-of-day, and temperature filters update the calendar, both clocks, temperature plot, and observation table together.

This is an improvement from Assignment 3 because filtering and date selection are two analytical interactions. The observation dropdown shows exact values. Comparing two selected dates side by side is the main new feature.

During my study, participants had difficulty scrolling between dates in the static version. I kept the calendar and added two dates side by side so users can compare them without switching back and forth.
![img_3.png](img_3.png)
![img_2.png](img_2.png)

Participants found the rings confusing and suggested percentage labels. I added labels onto the rings and kept a short explanation of the gap. ![img.png](img.png)
![img_1.png](img_1.png)


## Task 2
Finding 1: School parking availability was lower during the day

My question was whether school parking availability changed between early morning and afternoon. In the interface, this comparison uses School with the “Before 09:00” and “09:00 to 15:00” and "15:00 later" filters. The calendar, clocks, and observation table allow individual dates to be checked.

The 30 observations before 09:00 averaged 30.7% available. The 55 observations from 09:00 to 15:00 averaged only 4.7%. In 26 of those 55 daytime observations, there were no accessible spaces.

To check whether different observation dates explained the difference, I compared the 26 dates with observations in both periods. Daytime availability was lower on 21 dates, unchanged on two, and higher on three. 

This suggests that arriving earlier often provided more parking options. However, “before 09:00” includes different arrival times, and these observations do not establish exactly when the lot filled. 

My data could not fully determine whether temperature independently affects parking availability. School had only four observations at 70°F or above, compared with 97 below 70°F. Those observations also occurred at different times and on different dates, so any availability difference could reflect the observation schedule rather than temperature. More observations at similar times across warmer and cooler days would be needed to investigate this relationship. The current evidence does not show either that temperature affects parking or that it has no effect.

![img_5.png](img_5.png)

Finding 2: Gym availability usually increased between later visits

My question was whether gym parking became more available later in the day. This was investigated by selecting Gym and “15:00 and later,” then comparing dates using the clocks and exact observations.

There were 24 dates with at least two gym observations from 15:00 on. Availability increased from the first to last recorded visit on 20 dates, stayed the same on one, and decreased on three. The average change was an increase of 18.0 percentage points.

For example, on October 14, availability increased from 14.7% at 18:30 to 79.4% at 20:40. However, the pattern was not consistent. On November 5, it decreased from 58.8% at 16:20 to 14.7% at 17:30.

Later recorded visits usually had more available spaces, but the exact times varied between dates. The finding does not show that availability increased steadily throughout every evening.

![img_6.png](img_6.png)

Finding 3: The gym had more daytime availability on dates observed at both locations

My question was whether the difference between school and gym remained when comparing the same dates and time period. In the interface, this uses the “09:00 to 15:00” filter, switching between School and Gym while keeping the comparison dates selected.

Four dates had daytime observations at both locations. Their average percentages available were:

September 29: School 1.1%; Gym 73.5%.

October 2: School 4.4%; Gym 58.9%.

October 6: School 2.2%; Gym 75.0%.

October 13: School 2.2%; Gym 63.2%.

The gym had more available parking on all dates. Using percentages accounts for the different lot capacities.

This comparison includes seven school observations and eight gym observations. However, the visits were not simultaneous, and four dates are too few to generalize to every school day.

![img_7.png](img_7.png)

## Task 3

### Questions and data


In Assignment 1, I wanted to compare parking availability at school and the gym and investigate how it changed across days and times. I started with small observations collected during my regular visits. Because the lots have different capacities, I used percentages rather than comparing only the number of empty spaces.

As I collected more observations, my questions became more specific. I focused on changes within the same location and date, and comparisons within similar time periods. I also distinguished accessible spaces from empty spaces that were blocked. The final dataset contains 159 observations, and I added temperature readings to explore a possible weather relationship.

Unequal sampling remained an issue. School and gym visits often happened at different times, so an overall location average would be misleading. This led me to compare time periods within dates and restrict some location comparisons to dates observed at both lots. This was to make more even comparisons, though oberservations were still limited

### Visualization design


My early designs included calendars and clocks. The calendar organized observations by date, while the clock showed time and percentage available. 

![img_8.png](img_8.png)


In Assignment 2, I also explored a strip plot, but continued with the calendar and clocks because they supported my time based questions.

![img_9.png](img_9.png)


The original clocks used a 24-hour scale, leaving substantial unused space and increased cluttering. I shortened the school scale to 06:00–20:00 and the gym scale to 09:00–21:00. I also added hour ticks and an inner zero ring. These changes provided more room for observations and kept the time positions of visits with no available spaces.


![img_10.png](img_10.png)
![img_11.png](img_11.png)

### Evaluation and final interface

In Assignment 3, I compared static clocks with an interactive calendar. Participants reported difficulty scrolling between dates and interpreting the percentage rings. Interactive had lower average completed times, but it did not improve accuracy. 

For Assignment 4, I kept calendar selection and implemented two selected dates side by side. This was a callback to the comparison idea proposed in Assignment 2 and addresses the scrolling difficulty reported in Assignment 3. I also added percentage labels directly to the rings, again from the feedback from the study

The final R interface connects the calendar, clocks, and temperature plot through shared filters and date selection. The observation dropdown provides exact values when needed. 

### How my understanding changed

The analysis showed that school availability was generally lower during daytime observations, while gym availability usually increased between later visits. However, there were exceptions, so neither pattern describes every date. The gym also had more daytime availability on all four dates observed at both locations. 

I initially hoped temperature might help explain availability. The limited warm weather observations showed that my data could not separate temperature from time and date. This was mostly due to the project being done during the fall semester where temperatures tend to be cooler. A comparison during spring/summer/fall semesters would better explore the weather relationship. My understanding shifted from finding simple overall differences toward checking whether patterns persist across dates and recognizing when the evidence is insufficient.

## Task 4

### Challenge 1: Keeping the views connected
The final interface needed the calendar, two clocks, temperature plot, and table to use the same filters. If each view filtered the data separately, the displayed observations could become inconsistent.

I used one reactive dataset, filtered(), for the selected location, time period, and temperature band. Both comparison dates are then selected from that dataset:

visits_a <- reactive(filtered()[filtered()$Date == date_a(), ])
visits_b <- reactive(filtered()[filtered()$Date == date_b(), ])

The calendar counts, temperature plot, and table also use filtered(). This keeps the views connected when a filter changes.

Another issue was handling a selected date with no matching observations.The selected date stays in place and its clock displays “No visits match this date and filters.”

This taught me to separate the selected dates from the filtered observations. A date can remain selected even when its matching data is empty. The implementation is in app.R.

Challenge 2: Extending the original R app

I wanted to extend the previous app while keeping its existing code unchanged. I chose to continue with R/Shiny because it matched my earlier work.

The app uses a relative CSV path, so it needs to run from the folder containing its data. Keeping app.R, parking.csv, and www together and running the complete app folder resolved the problem.
This taught me that working directories affect how an R app runs. 


### Contributions
I did everything since I did not work with a group.

## Extra Credit

I added a smoothed availability curve with an adjustable bandwidth. The curve estimates the average parking availability around different times of day. Nearby observations receive more weight than observations farther away in time.

Changing the bandwidth recalculates the curve. A smaller bandwidth emphasizes local variation, while a larger bandwidth produces a broader trend. The location, time, and temperature filters also update this analysis.

For example, with School selected and all times and temperatures included, a 0.5 hour bandwidth estimated 29.8% availability at 08:00 and 1.6% at noon. A 1.5 hour bandwidth estimated 23.7% and 3.2%. Lower midday availability remained visible under both settings, although the estimated values changed.

The curve is shown only where at least three observations from two dates fall within one bandwidth of the displayed time. These estimates describe the collected visits, not continuous monitoring or predictions for a particular day. Unequal sampling can influence the curve, and wider bandwidths can hide short-term changes.


