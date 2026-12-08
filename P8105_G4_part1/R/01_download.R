# Optional live download. Run from Member1.Rproj. The supplied snapshot is ready.
# install.packages("jsonlite")
areas <- read.csv("scope/areas.csv")
dataset_id <- "730e0918-43bb-496a-8126-f3a5849316fe"
fields <- paste(c("id", "dataset_id", "datasetName", "occurrenceID", "eventID",
  "eventDate", "date_year", "locality", "samplingProtocol", "decimalLongitude",
  "decimalLatitude", "coordinateUncertaintyInMeters", "scientificName", "species",
  "speciesid", "family", "depth", "minimumDepthInMeters", "maximumDepthInMeters",
  "flags", "occurrenceStatus", "absence", "dropped", "individualCount",
  "organismQuantity", "organismQuantityType"), collapse = ",")
options(timeout = max(150, getOption("timeout")))
download_snapshot <- function(areas, destination = "raw_live") {
  if (dir.exists(destination)) stop("Choose a new folder for each live download.")
  staging <- tempfile(pattern = ".obis-", tmpdir = ".")
  dir.create(staging)
  on.exit(unlink(staging, recursive = TRUE))
  for (i in seq_len(nrow(areas))) {
    a <- areas[i, ]
    corners <- paste(c(a$west,a$east,a$east,a$west,a$west),
                     c(a$south,a$south,a$north,a$north,a$south), collapse = ",")
    query <- c(datasetid = dataset_id, taxonid = "10194",
               geometry = paste0("POLYGON((", corners, "))"),
               startdate = paste0(a$year, "-01-01"), enddate = paste0(a$year, "-12-31"),
               size = "5000", fields = fields)
    seen <- character()
    page <- 0L
    repeat {
      url <- paste0("https://api.obis.org/v3/occurrence?",
                    paste(names(query), vapply(query, utils::URLencode, "", reserved = TRUE),
                          sep = "=", collapse = "&"))
      tmp <- tempfile(tmpdir = staging)
      utils::download.file(url, tmp, mode = "wb", quiet = TRUE)
      bytes <- readBin(tmp, "raw", n = file.size(tmp))
      response <- jsonlite::fromJSON(rawToChar(bytes))
      ids <- response$results$id
      if (!length(ids) || anyNA(ids) || anyDuplicated(c(seen, ids)))
        stop("Empty or repeated records. Check query and rerun.")
      if (page == 0L) target <- response$total
      if (response$total != target) stop("Source changed during download.")
      seen <- c(seen, ids)
      page <- page + 1L
      out <- gzfile(file.path(staging, sprintf("%s_%03d.json.gz", a$area, page)), "wb")
      writeBin(bytes, out)
      close(out)
      unlink(tmp)
      message(a$area, ": ", length(seen), "/", target)
      if (length(seen) == target) break
      if (length(seen) > target) stop("Unexpected row total.")
      query["after"] <- tail(ids, 1)
    }
  }
  if (!file.rename(staging, destination)) stop("Could not finalize download.")
}
download_snapshot(areas)
