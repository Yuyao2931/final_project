# Run from Member1.Rproj after 03_prepare_and_check.R.
# All outputs here use the original search areas, before a record-level spatial join.
areas <- read.csv("scope/areas.csv")
events <- read.csv("output/survey_events.csv", na.strings = c("", "NA"))
review <- read.csv("output/species_review.csv.gz", na.strings = c("", "NA"))

survey_date <- as.Date(events$eventDate)
events$year <- as.integer(format(survey_date, "%Y"))
events$month <- as.integer(format(survey_date, "%m"))
event_fields <- c("query_area", "year", "month", "eventID")
dated_events <- unique(events[complete.cases(events[event_fields]), event_fields])

monthly_tables <- vector("list", nrow(areas))
depth_tables <- vector("list", nrow(areas))
for (i in seq_len(nrow(areas))) {
  area <- areas$area[i]
  year <- areas$year[i]
  in_area_year <- dated_events$query_area == area & dated_events$year == year
  selected_events <- dated_events[in_area_year, ]
  monthly_tables[[i]] <- data.frame(
    query_area = area, year = year, month = 1:12,
    survey_events = tabulate(selected_events$month, nbins = 12)
  )

  depths <- review$depth[review$query_area == area & review$date_year == year]
  measured <- depths[is.finite(depths)]
  depth_tables[[i]] <- data.frame(
    query_area = area, year = year, species_review_records = length(depths),
    records_with_depth = length(measured), records_without_depth = sum(!is.finite(depths)),
    min_depth_m = if (length(measured)) min(measured) else NA_real_,
    max_depth_m = if (length(measured)) max(measured) else NA_real_
  )
}

monthly_coverage <- do.call(rbind, monthly_tables)
depth_coverage <- do.call(rbind, depth_tables)
write.csv(monthly_coverage, "output/monthly_survey_coverage.csv", row.names = FALSE)
write.csv(depth_coverage, "output/depth_coverage.csv", row.names = FALSE)
print(xtabs(survey_events ~ query_area + month, data = monthly_coverage))
print(depth_coverage, row.names = FALSE)
