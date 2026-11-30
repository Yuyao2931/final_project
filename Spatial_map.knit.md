---
title: "Spacial_map"
output: github_document
---



The sanctuary assignments were provided in the cleaned survey-event data. Use these existing assignments together with the NOAA sanctuary boundaries to summarize survey locations and prepare the data for interactive mapping.


``` r
survey_events =
  read_csv(
    "data/survey_events.csv",
    show_col_types = FALSE
  )

sanctuary_boundaries =
  st_read(
    "data/sanctuary_boundaries.geojson",
    quiet = TRUE
  )

fish_records =
  read_csv(
    "data/fish_records.csv",
    show_col_types = FALSE
  )
```

Before combining the species information, summarized the survey-event data at the unique site level. This created one row per survey location with the number of survey events and retained fish records at each site.


``` r
site_summary =
  survey_events |>
  group_by(
    sanctuary,
    locality,
    decimalLongitude,
    decimalLatitude
  ) |>
  summarize(
    n_surveys = n(),
    n_fish_records = sum(retained_fish_records)
  ) |>
  ungroup()
```

The next step is to summarize the fish records at each survey site so that the final interactive map can display both survey information and marine species information.


``` r
species_richness =
  fish_records |>
  distinct(
    sanctuary,
    locality,
    decimalLongitude,
    decimalLatitude,
    species
  ) |>
  count(
    sanctuary,
    locality,
    decimalLongitude,
    decimalLatitude,
    name = "species_richness"
  )
```

Next, summarized the fish records to identify the species most frequently recorded across survey events at each survey site.


``` r
species_frequency =
  fish_records |>
  distinct(
    sanctuary,
    locality,
    decimalLongitude,
    decimalLatitude,
    species,
    eventID
  ) |>
  count(
    sanctuary,
    locality,
    decimalLongitude,
    decimalLatitude,
    species,
    name = "n_events"
  )
```

To identify the species most commonly recorded at each survey site, need to rank species by the number of survey events in which they were observed and retained species ranked within the top three recording frequencies at each location.


``` r
top_species =
  species_frequency |>
  group_by(
    sanctuary,
    locality,
    decimalLongitude,
    decimalLatitude
  ) |>
  mutate(
    species_rank = min_rank(desc(n_events))
  ) |>
  filter(species_rank <= 3) |>
  arrange(
    sanctuary,
    locality,
    species_rank
  ) |>
  ungroup()
```

The top species were then combined into a single summary for each survey site so that they could be displayed clearly in the interactive map.


``` r
top_species_summary =
  top_species |>
  group_by(
    sanctuary,
    locality,
    decimalLongitude,
    decimalLatitude
  ) |>
  summarize(
    top_species = str_c(species, collapse = ", ")
  ) |>
  ungroup()
```

The species richness and top-species summaries were then added to the site-level survey data to create the final dataset used for mapping.


``` r
site_map_data =
  site_summary |>
  left_join(
    species_richness,
    by = c(
      "sanctuary",
      "locality",
      "decimalLongitude",
      "decimalLatitude"
    )
  ) |>
  left_join(
    top_species_summary,
    by = c(
      "sanctuary",
      "locality",
      "decimalLongitude",
      "decimalLatitude"
    )
  ) |>
  mutate(
    site_name = locality |>
      str_replace_all("_", " ") |>
      str_to_title() |>
      str_replace("^Sci\\b", "Santa Cruz Island –") |>
      str_replace("\\bGull Isle\\b", "Gull Island") |>
      str_replace(" Uc$", " – Upcoast") |>
      str_replace(" Dc$", " – Downcoast") |>
      str_replace(" Cen$", " – Center") |>
      str_replace(" W$", " – West") |>
      str_replace(" E$", " – East") |>
      str_replace("^Macabee\\b", "MacAbee")
  )
```

Finally, I created an interactive map showing the NOAA sanctuary boundaries and the PISCO survey sites. Clicking a survey site displays information about survey effort and the fish species recorded at that location.


``` r
pal =
  colorNumeric(
    palette = "viridis",
    domain = site_map_data$species_richness
  )

dive_map =
  leaflet() |>
  addTiles() |>
  addPolygons(
    data = sanctuary_boundaries,
    weight = 2,
    fillOpacity = 0.1,
    popup = ~sanctuary
  ) |>
  addCircleMarkers(
    data = site_map_data,
    lng = ~decimalLongitude,
    lat = ~decimalLatitude,
    radius = 5,
    color = ~pal(species_richness),
    fillColor = ~pal(species_richness),
    fillOpacity = 0.8,
    popup = ~paste0(
      "<b>", site_name, "</b>",
      "<br>Sanctuary: ", sanctuary,
      "<br>Survey events: ", n_surveys,
      "<br>Fish records: ", n_fish_records,
      "<br>Recorded species: ", species_richness,
      "<br>Top recorded species: ", top_species
    )
  ) |> 
  addLegend(
  position = "bottomright",
  pal = pal,
  values = site_map_data$species_richness,
  title = "Recorded species"
)

dive_map
```

![](Spatial_map_files/figure-gfm/unnamed-chunk-8-1.png)<!-- -->





