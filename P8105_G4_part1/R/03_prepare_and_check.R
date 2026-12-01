# Run in Member1.Rproj. Default uses the included 2018 frozen snapshot.
library(jsonlite)
folder <- getOption("p8105.raw", "raw")
areas <- read.csv("scope/areas.csv")
length_ids <- read.csv("scope/positive_length_ids.csv")$occurrenceID
stopifnot(all(areas$year %in% readLines("scope/length_years.txt")))
fields <- c("id","dataset_id","datasetName","occurrenceID","eventID","eventDate",
  "date_year","locality","samplingProtocol","decimalLongitude","decimalLatitude",
  "coordinateUncertaintyInMeters","scientificName","species","speciesid","family",
  "depth","minimumDepthInMeters","maximumDepthInMeters","occurrenceStatus",
  "absence","dropped","individualCount","organismQuantity","organismQuantityType")
read_area <- function(a) {
  files <- sort(list.files(folder, pattern = paste0("^",a$area,"_[0-9]+\\.json\\.gz$"),
                           full.names = TRUE))
  stopifnot(length(files) > 0)
  totals <- numeric(length(files))
  pages <- vector("list", length(files))
  for (i in seq_along(files)) {
    con <- gzfile(files[i], "rt")
    page <- tryCatch(fromJSON(paste(readLines(con, warn = FALSE), collapse = "\n")),
                     finally = close(con))
    totals[i] <- page$total
    df <- page$results
    for (k in setdiff(fields, names(df))) df[[k]] <- NA
    pages[[i]] <- df[, fields]
  }
  x <- do.call(rbind, pages)
  stopifnot(length(unique(totals)) == 1, nrow(x) == totals[1], !anyNA(x$id),
            !anyDuplicated(x$id), all(x$date_year == a$year),
            all(x$dataset_id == "730e0918-43bb-496a-8126-f3a5849316fe"))
  x$query_area <- a$area
  x
}
fish <- do.call(rbind, lapply(seq_len(nrow(areas)), function(i) read_area(areas[i, ])))
stopifnot(!anyDuplicated(fish$id), !anyNA(fish$occurrenceID))
fish$valid_coordinates <- with(fish, !is.na(decimalLatitude) & !is.na(decimalLongitude) &
                                abs(decimalLatitude) <= 90 & abs(decimalLongitude) <= 180)
fish$species_identified <- !is.na(fish$speciesid) & !is.na(fish$species) & fish$species != ""
fish$positive_count <- !is.na(fish$individualCount) & fish$individualCount > 0
fish$positive_weight <- !is.na(fish$organismQuantity) & fish$organismQuantity > 0 &
  fish$organismQuantityType %in% "wet weight of all fish in row"
fish$positive_length <- fish$occurrenceID %in% length_ids
fish$measurement_supported <- fish$positive_count | fish$positive_weight | fish$positive_length
fish$for_species_review <- with(fish, valid_coordinates & species_identified &
    occurrenceStatus %in% "present" & absence %in% FALSE & dropped %in% FALSE &
    measurement_supported)
write_compressed <- function(x, filename) {
  con <- gzfile(file.path("output", filename), "wt")
  on.exit(close(con))
  write.csv(x, con, row.names = FALSE, na = "")
}
dir.create("output", showWarnings = FALSE)
write_compressed(fish,"shared_fish_records.csv.gz")
write_compressed(fish[fish$for_species_review, ],"species_review.csv.gz")
qc <- function(x) data.frame(
  query_area = x$query_area[1], records = nrow(x), events = length(unique(na.omit(x$eventID))),
  sites = length(unique(na.omit(x$locality))), missing_event_date = sum(is.na(x$eventDate)),
  missing_species_id = sum(is.na(x$speciesid)), missing_depth = sum(is.na(x$depth)),
  invalid_or_missing_coordinates = sum(!x$valid_coordinates),
  duplicate_obis_id = sum(duplicated(x$id)), duplicate_occurrence_id = sum(duplicated(x$occurrenceID)),
  present = sum(x$occurrenceStatus %in% "present"), positive_weight = sum(x$positive_weight),
  positive_length = sum(x$positive_length), positive_count = sum(x$positive_count),
  measurement_supported = sum(x$measurement_supported),
  without_positive_measurement = sum(!x$measurement_supported),
  species_review_rows = sum(x$for_species_review),
  first_event = min(x$eventDate, na.rm = TRUE), last_event = max(x$eventDate, na.rm = TRUE))
summary_table <- do.call(rbind, lapply(split(fish, fish$query_area), qc))
write.csv(summary_table,"output/qc_by_area.csv",row.names = FALSE)
# Keep distinct survey events visible for sampling coverage and later comparisons.
events <- unique(fish[c("query_area","eventID","eventDate","locality","samplingProtocol")])
write.csv(events,"output/survey_events.csv",row.names = FALSE, na = "")
print(summary_table, row.names = FALSE)
