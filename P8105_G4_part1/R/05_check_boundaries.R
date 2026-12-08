# Optional geographic check of the two 2018 study areas.
# Produces an area-level check. The mapping lead can return a record-level key.
library(sf)
records <- read.csv("output/shared_fish_records.csv.gz")
boundary_files <- c(monterey = "scope/NOAA_Monterey_Bay_boundary.zip",
                    channel = "scope/NOAA_Channel_Islands_boundary.zip")
epsg_codes <- c(monterey = 32610L, channel = 32611L)  # Local WGS84 UTM zones
confirmed_names <- c(monterey = "Monterey Bay", channel = "Channel Islands")

check_boundary <- function(area) {
  temp_dir <- tempfile("noaa_boundary_")
  dir.create(temp_dir)
  on.exit(unlink(temp_dir, recursive = TRUE))
  files <- unzip(boundary_files[[area]], exdir = temp_dir)
  shape_file <- files[grepl("\\.shp$", files, ignore.case = TRUE)]
  stopifnot(length(shape_file) == 1)
  boundary <- st_read(shape_file, quiet = TRUE)
  boundary <- st_make_valid(st_transform(boundary, epsg_codes[[area]]))

  coord_fields <- c("decimalLongitude", "decimalLatitude")
  selected <- records$query_area == area & records$valid_coordinates
  coords <- unique(records[selected, coord_fields, drop = FALSE])
  points <- st_as_sf(coords, coords = coord_fields, crs = 4326)
  points <- st_transform(points, st_crs(boundary))
  inside <- lengths(st_intersects(points, boundary)) > 0
  data.frame(query_area = area, sanctuary = unname(confirmed_names[area]),
             unique_coordinates = nrow(coords), within_or_on_boundary = sum(inside),
             outside = sum(!inside))
}

stopifnot(setequal(unique(records$query_area), names(boundary_files)))
boundary_check <- do.call(rbind, lapply(names(boundary_files), check_boundary))
write.csv(boundary_check, "output/boundary_check.csv", row.names = FALSE)
print(boundary_check, row.names = FALSE)
