# Build the team's 2018 data from the included OBIS snapshot and NOAA boundaries.
# Required packages: jsonlite and sf.
# In Member1.Rproj: source("prepare_data.R")
# From the team repository: source("P8105_Member1/prepare_data.R", chdir = TRUE)
source("R/03_prepare_and_check.R")
source("R/04_check_coverage.R")
source("R/05_check_boundaries.R")

# Export the fish records, survey events, and sanctuary polygons.
library(sf)

full <- read.csv("output/shared_fish_records.csv.gz")
fish <- read.csv("output/species_review.csv.gz")
stopifnot(!anyDuplicated(full$id), !anyDuplicated(fish$id),
          setequal(fish$id, full$id[full$for_species_review]))
target <- file.path("output", "team")
dir.create(target, showWarnings = FALSE)

read_boundary <- function(archive, sanctuary) {
  folder <- tempfile("noaa_")
  dir.create(folder)
  on.exit(unlink(folder, recursive = TRUE))
  pieces <- unzip(archive, exdir = folder)
  shp <- pieces[grepl("\\.shp$", pieces, ignore.case = TRUE)]
  stopifnot(length(shp) == 1)
  geometry <- st_geometry(st_read(shp, quiet = TRUE))
  projected <- st_make_valid(st_transform(geometry, 3310))
  footprint <- st_cast(st_union(projected), "MULTIPOLYGON")
  st_sf(sanctuary = sanctuary, geometry = footprint)
}
boundaries <- rbind(
  read_boundary("scope/NOAA_Monterey_Bay_boundary.zip", "Monterey Bay"),
  read_boundary("scope/NOAA_Channel_Islands_boundary.zip", "Channel Islands")
)

# In this snapshot a survey event has one date, one site coordinate, and
# either a single depth or a missing depth across all its occurrence rows.
event_fields <- c("eventID", "eventDate", "locality", "samplingProtocol", "depth",
                  "decimalLongitude", "decimalLatitude", "coordinateUncertaintyInMeters")
events <- unique(full[event_fields])
stopifnot(!anyNA(events$eventID), !anyDuplicated(events$eventID),
          all(full$valid_coordinates), !anyNA(events$eventDate))
points <- st_as_sf(events, coords = c("decimalLongitude","decimalLatitude"), crs = 4326)
matches <- st_intersects(st_transform(points, st_crs(boundaries)), boundaries)
stopifnot(all(lengths(matches) == 1))
events$sanctuary <- boundaries$sanctuary[unlist(matches, use.names = FALSE)]
events$month <- as.integer(format(as.Date(events$eventDate), "%m"))
names(events)[names(events) == "depth"] <- "depth_m"

key <- match(fish$eventID, events$eventID)
stopifnot(!anyNA(key))
fish$sanctuary <- events$sanctuary[key]
fish$month <- events$month[key]
names(fish)[names(fish) == "depth"] <- "depth_m"
events$retained_fish_records <- tabulate(key, nbins = nrow(events))

fish_columns <- c("id", "occurrenceID", "eventID", "sanctuary", "locality", "eventDate",
                  "month", "depth_m", "decimalLongitude", "decimalLatitude",
                  "speciesid", "species", "family", "positive_weight", "positive_length")
event_columns <- c("eventID", "sanctuary", "locality", "eventDate", "month",
                   "depth_m", "decimalLongitude", "decimalLatitude",
                   "coordinateUncertaintyInMeters", "samplingProtocol", "retained_fish_records")
fish <- fish[order(fish$sanctuary, fish$eventDate, fish$eventID, fish$species, fish$id), fish_columns]
events <- events[order(events$sanctuary, events$eventDate, events$eventID), event_columns]
write.csv(fish, file.path(target, "fish_records.csv"), row.names = FALSE, na = "")
write.csv(events, file.path(target, "survey_events.csv"), row.names = FALSE, na = "")

geojson <- file.path(target, "sanctuary_boundaries.geojson")
st_write(st_transform(boundaries, "OGC:CRS84"), geojson, driver = "GeoJSON",
         delete_layer = TRUE, quiet = TRUE,
         layer_options = c("RFC7946=YES", "COORDINATE_PRECISION=9"))
