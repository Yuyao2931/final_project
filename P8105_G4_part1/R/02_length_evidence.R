# Optional. Rebuild the source-specific length evidence before using a new year.
# Project root must be the working directory. Downloads the full publisher archive.
yrs <- as.character(unique(read.csv("scope/areas.csv")$year))
read_lengths <- function(archive, years) {
  con <- unz(archive, "extendedmeasurementorfact.txt", open = "rb")
  on.exit(close(con))
  header <- strsplit(sub("\r$", "", readLines(con, n = 1)), "\t")[[1]]
  out <- list()
  repeat {
    lines <- readLines(con, n = 40000, warn = FALSE)
    if (!length(lines)) break
    use <- grepl(paste0("_(", paste(years, collapse = "|"), ")[0-9]{4}_"), lines) &
      grepl("_fish_occ", lines, fixed = TRUE)
    if (!any(use)) next
    x <- read.delim(text = paste(lines[use], collapse = "\n"), header = FALSE,
                    col.names = header, quote = "", fill = TRUE, comment.char = "")
    x <- x[x$measurementType %in% c("length", "minimum length", "maximum length") &
           !is.na(suppressWarnings(as.numeric(x$measurementValue))) &
           suppressWarnings(as.numeric(x$measurementValue)) > 0, ]
    out[[length(out) + 1L]] <- unique(x$occurrenceID)
  }
  sort(unique(as.character(unlist(out))))
}
archive <- getOption("p8105.archive", tempfile(fileext = ".zip"))
if (!file.exists(archive)) {
  options(timeout = max(600, getOption("timeout")))
  download.file("https://ipt-obis.gbif.us/archive.do?r=pisco_kelp_forest_survey",
                archive, mode = "wb")
}
length_ids <- read_lengths(archive, yrs)
write.csv(data.frame(occurrenceID = length_ids), "scope/positive_length_ids.csv",
          row.names = FALSE)
writeLines(yrs, "scope/length_years.txt")
