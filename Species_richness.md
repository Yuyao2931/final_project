Recorded Fish Species Richness
================

## Research question and analytical approach

How does recorded ray-finned fish species richness differ between
Monterey Bay and Channel Islands National Marine Sanctuaries, and how
might differences in survey coverage affect this comparison?

We use the team’s cleaned 2018 PISCO survey data to compare recorded
fish species richness, defined as the number of distinct species IDs.

Because survey coverage differs between the two sanctuaries, we examine
monthly and event-level richness and use rarefaction to compare richness
under standardized survey-event counts.

## Data import and quality checks

``` r
fish_records =
  read_csv(
    "data/fish_records.csv",
    show_col_types = FALSE
  )

survey_events =
  read_csv(
    "data/survey_events.csv",
    show_col_types = FALSE
  )

stopifnot(
  !anyDuplicated(fish_records$id),
  !anyDuplicated(survey_events$eventID),
  !anyNA(fish_records$speciesid),
  !anyNA(fish_records$eventID),
  !anyNA(survey_events$eventID),
  !anyNA(survey_events$month),
  all(lubridate::year(survey_events$eventDate) == 2018),
  all(fish_records$eventID %in% survey_events$eventID),
  setequal(
    unique(survey_events$sanctuary),
    names(sanctuary_colors)
  )
)

record_check =
  survey_events |>
  select(eventID, retained_fish_records) |>
  left_join(
    count(fish_records, eventID, name = "n_records"),
    by = "eventID"
  ) |>
  mutate(n_records = replace_na(n_records, 0L))

stopifnot(
  all(
    record_check$retained_fish_records ==
      record_check$n_records
  )
)

event_key =
  survey_events |>
  select(eventID, sanctuary, month)

stopifnot(
  nrow(
    anti_join(
      fish_records,
      event_key,
      by = c("eventID", "sanctuary", "month")
    )
  ) == 0
)
```

The shared dataset contains 9,813 retained fish records and 1,250 survey
events. The occurrence and event identifiers are unique within their
respective tables, and retained record counts agree between files.

Survey effort is measured using all survey events, including events
without retained fish records.

## Overall recorded richness and survey effort

``` r
richness_summary =
  fish_records |>
  group_by(sanctuary) |>
  summarize(
    recorded_species = n_distinct(speciesid),
    fish_records = n(),
    .groups = "drop"
  ) |>
  left_join(
    survey_events |>
      group_by(sanctuary) |>
      summarize(
        survey_events = n_distinct(eventID),
        surveyed_locations = n_distinct(
          decimalLongitude, decimalLatitude
        ),
        months_covered = n_distinct(month),
        .groups = "drop"
      ),
    by = "sanctuary"
  )

richness_summary |>
  mutate(across(where(is.numeric), fmt)) |>
  knitr::kable(
    col.names = c(
      "Sanctuary",
      "Recorded species",
      "Retained fish records",
      "Survey events",
      "Survey coordinates",
      "Months covered"
    )
  )
```

| Sanctuary | Recorded species | Retained fish records | Survey events | Survey coordinates | Months covered |
|:---|:---|:---|:---|:---|:---|
| Channel Islands | 32 | 5,125 | 521 | 24 | 3 |
| Monterey Bay | 38 | 4,688 | 729 | 26 | 3 |

``` r
richness_summary |>
  ggplot(
    aes(
      x = sanctuary,
      y = recorded_species,
      fill = sanctuary
    )
  ) +
  geom_col(width = 0.58, show.legend = FALSE) +
  geom_text(
    aes(label = recorded_species),
    vjust = -0.5,
    size = 4.5
  ) +
  scale_fill_manual(values = sanctuary_colors) +
  scale_y_continuous(
    expand = expansion(mult = c(0, 0.15))
  ) +
  labs(
    title = "Recorded fish species richness by sanctuary",
    subtitle = "All available survey months in 2018",
    x = NULL,
    y = "Distinct recorded species"
  ) +
  richness_theme
```

![](Species_richness_files/figure-gfm/overall-plot-1.png)<!-- -->

Monterey Bay recorded 38 species, compared with 32 in Channel Islands.

Monterey Bay had 729 survey events, while Channel Islands had 521.
However, Channel Islands had more retained fish records.

A retained fish record is not necessarily equivalent to a unique
individual fish. Differences in survey events, sampling locations, and
temporal coverage complicate the interpretation of cumulative species
richness.

## Monthly survey coverage

``` r
monthly_summary =
  survey_events |>
  count(
    sanctuary, month,
    name = "survey_events"
  ) |>
  left_join(
    fish_records |>
      group_by(sanctuary, month) |>
      summarize(
        fish_records = n(),
        recorded_species = n_distinct(speciesid),
        .groups = "drop"
      ),
    by = c("sanctuary", "month")
  ) |>
  mutate(
    across(
      c(fish_records, recorded_species),
      ~replace_na(.x, 0L)
    )
  ) |>
complete(
  sanctuary,
  month = full_seq(month, 1)
)

monthly_summary |>
  mutate(
    month = month.abb[month],
    across(
      where(is.numeric),
      ~if_else(is.na(.x), "—", fmt(.x))
    )
  ) |>
  knitr::kable(
    col.names = c(
      "Sanctuary", "Month", "Survey events",
      "Retained fish records", "Recorded species"
    )
  )
```

| Sanctuary       | Month | Survey events | Retained fish records | Recorded species |
|:----------------|:------|:--------------|:----------------------|:-----------------|
| Channel Islands | Jul   | —             | —                     | —                |
| Channel Islands | Aug   | 319           | 2,946                 | 29               |
| Channel Islands | Sep   | 175           | 1,927                 | 28               |
| Channel Islands | Oct   | 27            | 252                   | 22               |
| Monterey Bay    | Jul   | 192           | 1,579                 | 29               |
| Monterey Bay    | Aug   | 207           | 1,309                 | 27               |
| Monterey Bay    | Sep   | 330           | 1,800                 | 29               |
| Monterey Bay    | Oct   | —             | —                     | —                |

A dash indicates that no survey events were available for the
corresponding month. It does not indicate the absence of fish.

``` r
monthly_summary |>
  pivot_longer(
    c(survey_events, fish_records, recorded_species),
    names_to = "metric",
    values_to = "value"
  ) |>
  mutate(
    metric = factor(
      metric,
      levels = c(
        "survey_events",
        "fish_records",
        "recorded_species"
      ),
      labels = c(
        "Survey events",
        "Retained fish records",
        "Recorded species"
      )
    )
  ) |>
  filter(!is.na(value)) |>
  ggplot(
    aes(
      x = factor(
        month,
        levels = sort(unique(monthly_summary$month)),
        labels = month.abb[
          sort(unique(monthly_summary$month))
        ]
      ),
      y = value,
      fill = sanctuary
    )
  ) +
  geom_col(
    position = position_dodge2(
      width = 0.8, preserve = "single"
    ),
    width = 0.7
  ) +
  facet_wrap(
    ~metric,
    scales = "free_y",
    ncol = 1
  ) +
  scale_fill_manual(values = sanctuary_colors) +
  scale_x_discrete(drop = FALSE) +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(
    title = "Survey coverage and recorded richness by month",
    subtitle = "Temporal coverage differs between sanctuaries",
    x = NULL,
    y = NULL,
    fill = NULL,
    caption = "Missing bars represent months without survey events."
  ) +
  richness_theme +
  theme(panel.spacing = grid::unit(1, "lines"))
```

![](Species_richness_files/figure-gfm/monthly-plot-1.png)<!-- -->

Monterey Bay was surveyed from July through September, while Channel
Islands was surveyed from August through October. Comparing all
available months may therefore introduce differences related to temporal
coverage.

Because only one year is represented, these data cannot establish
recurring seasonal patterns.

## Comparison restricted to shared months

``` r
shared_months =
  survey_events |>
  distinct(sanctuary, month) |>
  count(month) |>
  filter(n == n_distinct(survey_events$sanctuary)) |>
  pull(month)

stopifnot(length(shared_months) > 0)

shared_label =
  paste(
    month.name[sort(shared_months)],
    collapse = "–"
  )

shared_fish =
  fish_records |>
  filter(month %in% shared_months)

shared_events =
  survey_events |>
  filter(month %in% shared_months)

shared_summary =
  shared_fish |>
  group_by(sanctuary) |>
  summarize(
    recorded_species = n_distinct(speciesid),
    fish_records = n(),
    .groups = "drop"
  ) |>
  left_join(
    count(
      shared_events,
      sanctuary,
      name = "survey_events"
    ),
    by = "sanctuary"
  )

shared_summary |>
  mutate(across(where(is.numeric), fmt)) |>
  knitr::kable(
    col.names = c(
      "Sanctuary",
      "Recorded species",
      "Retained fish records",
      "Survey events"
    )
  )
```

| Sanctuary       | Recorded species | Retained fish records | Survey events |
|:----------------|:-----------------|:----------------------|:--------------|
| Channel Islands | 32               | 4,873                 | 494           |
| Monterey Bay    | 33               | 3,109                 | 537           |

``` r
bind_rows(
  richness_summary |>
    select(sanctuary, recorded_species) |>
    mutate(period = "All surveyed months"),

  shared_summary |>
    select(sanctuary, recorded_species) |>
    mutate(period = shared_label)
) |>
  mutate(
    period = factor(
      period,
      levels = c("All surveyed months", shared_label)
    )
  ) |>
  ggplot(
    aes(
      x = period,
      y = recorded_species,
      fill = sanctuary
    )
  ) +
  geom_col(
    position = position_dodge(width = 0.75),
    width = 0.65
  ) +
  geom_text(
    aes(label = recorded_species),
    position = position_dodge(width = 0.75),
    vjust = -0.5
  ) +
  scale_fill_manual(values = sanctuary_colors) +
  scale_y_continuous(
    expand = expansion(mult = c(0, 0.15))
  ) +
  labs(
    title = "The richness gap narrows in shared survey months",
    x = NULL,
    y = "Distinct recorded species",
    fill = NULL
  ) +
  richness_theme
```

![](Species_richness_files/figure-gfm/shared-plot-1.png)<!-- -->

Restricting the analysis to August–September changes the observed
richness gap from 6 to 1 species.

Monterey Bay and Channel Islands recorded 33 and 32 species,
respectively, during the shared months.

This sensitivity to the observation window suggests that the original
difference should not be interpreted as evidence of higher underlying
biodiversity.

## Event-level species richness

Cumulative richness does not necessarily describe the number of species
recorded in a typical survey.

To explore this distinction, we count distinct species within each
survey event during the shared months. Events without retained fish
records are assigned zero recorded species, rather than being
interpreted as containing no fish.

``` r
event_richness =
  shared_events |>
  select(sanctuary, month, eventID) |>
  left_join(
    shared_fish |>
      distinct(sanctuary, eventID, speciesid) |>
      count(
        sanctuary, eventID,
        name = "recorded_species"
      ),
    by = c("sanctuary", "eventID")
  ) |>
  mutate(
    recorded_species = replace_na(
      recorded_species, 0L
    )
  )

event_summary =
  event_richness |>
  group_by(sanctuary) |>
  summarize(
    n_events = n(),
    mean_species = mean(recorded_species),
    median_species = median(recorded_species),
    iqr_species = IQR(recorded_species),
    zero_events = sum(recorded_species == 0),
    pct_zero = mean(recorded_species == 0),
    .groups = "drop"
  )

event_summary |>
  mutate(
    mean_species = fmt(mean_species, 2),
    pct_zero = scales::percent(
      pct_zero, accuracy = 0.1
    )
  ) |>
  knitr::kable(
    col.names = c(
      "Sanctuary", "Events", "Mean", "Median",
      "IQR", "Zero retained species", "Percent zero"
    )
  )
```

| Sanctuary       | Events | Mean | Median | IQR | Zero retained species | Percent zero |
|:----------------|-------:|:-----|-------:|----:|----------------------:|:-------------|
| Channel Islands |    494 | 3.84 |      3 |   5 |                    61 | 12.3%        |
| Monterey Bay    |    537 | 2.29 |      2 |   2 |                   105 | 19.6%        |

``` r
event_richness |>
  ggplot(
    aes(
      x = sanctuary,
      y = recorded_species,
      color = sanctuary
    )
  ) +
  geom_jitter(
    position = position_jitter(
      width = 0.17,
      height = 0,
      seed = 8105
    ),
    alpha = 0.13,
    size = 1.25,
    show.legend = FALSE
  ) +
  geom_boxplot(
    aes(fill = sanctuary),
    width = 0.32,
    alpha = 0.25,
    outlier.shape = NA,
    show.legend = FALSE
  ) +
  scale_color_manual(values = sanctuary_colors) +
  scale_fill_manual(values = sanctuary_colors) +
  scale_y_continuous(
  limits = c(0, NA),
  breaks = seq(0, 12, by = 2)
) +
  labs(
    title = "Recorded species richness varies across survey events",
    subtitle = paste(shared_label, "2018"),
    x = NULL,
    y = "Distinct recorded species per event",
    caption = "Each point represents one survey event."
  ) +
  richness_theme
```

![](Species_richness_files/figure-gfm/event-level-plot-1.png)<!-- -->

The mean recorded richness per event was 2.29 in Monterey Bay and 3.84
in Channel Islands.

The corresponding medians were 2 and 3.

Although Monterey Bay recorded more species cumulatively, Channel
Islands recorded more species per survey event on average in the current
dataset.

These summaries remain sensitive to monthly survey effort, survey
conditions, and record retention. A scientific survey event is not
equivalent to a recreational dive.

## Event-based rarefaction

To compare richness at equivalent numbers of survey events, we use
sample-based rarefaction following the general approach described by
[Gotelli and Colwell
(2001)](https://doi.org/10.1046/j.1461-0248.2001.00230.x).

For a species recorded in q out of N events, the probability of
recording that species in a random subset of m events sampled without
replacement is:

$$
P = 1 - \frac{\binom{N-q}{m}}{\binom{N}{m}}
$$

Summing these probabilities across species gives the expected number of
distinct recorded species.

All survey events are included, even those without retained fish
records. This is a descriptive standardization of observed richness
rather than an estimate of true biodiversity.

``` r
incidence =
  shared_fish |>
  distinct(sanctuary, eventID, speciesid) |>
  count(sanctuary, speciesid, name = "q")

event_totals =
  shared_events |>
  count(sanctuary, name = "N")

max_common_events =
  min(event_totals$N)

expected_richness = function(q, N, m) {

  # q: number of events recording a species
  # N: total available survey events
  # m: number of selected survey events

  sum(
    -expm1(
      lchoose(N - q, m) - lchoose(N, m)
    )
  )
}

rarefaction =
  incidence |>
  left_join(event_totals, by = "sanctuary") |>
  group_by(sanctuary) |>
  reframe(
    sampled_events = 0:max_common_events,
    expected_species = map_dbl(
      sampled_events,
      ~expected_richness(q, first(N), .x)
    )
  )

reference_events =
  sort(
    unique(
      c(
        c(100, 250)[c(100, 250) <= max_common_events],
        max_common_events
      )
    )
  )

rarefaction |>
  filter(sampled_events %in% reference_events) |>
  mutate(
    expected_species = fmt(expected_species, 2)
  ) |>
  knitr::kable(
    col.names = c(
      "Sanctuary",
      "Survey events sampled",
      "Expected recorded species"
    )
  )
```

| Sanctuary       | Survey events sampled | Expected recorded species |
|:----------------|----------------------:|:--------------------------|
| Channel Islands |                   100 | 25.26                     |
| Channel Islands |                   250 | 29.56                     |
| Channel Islands |                   494 | 32.00                     |
| Monterey Bay    |                   100 | 23.72                     |
| Monterey Bay    |                   250 | 29.07                     |
| Monterey Bay    |                   494 | 32.59                     |

``` r
rarefaction |>
  ggplot(
    aes(
      x = sampled_events,
      y = expected_species,
      color = sanctuary
    )
  ) +
  geom_line(linewidth = 1.1) +
  geom_point(
    data = rarefaction |>
      filter(sampled_events %in% reference_events),
    size = 2.5
  ) +
  scale_color_manual(values = sanctuary_colors) +
  scale_x_continuous(
    breaks = c(0, reference_events)
  ) +
  scale_y_continuous(limits = c(0, NA)) +
  labs(
    title = "Expected recorded richness at equal survey effort",
    subtitle = paste(
      "Event-based rarefaction,", shared_label, "2018"
    ),
    x = "Number of randomly selected survey events",
    y = "Expected recorded species",
    color = NULL,
    caption = "Curves show expectations, not confidence intervals."
  ) +
  richness_theme
```

![](Species_richness_files/figure-gfm/rarefaction-plot-1.png)<!-- -->

At 494 survey events, expected recorded richness was 32.59 species in
Monterey Bay and 32.00 in Channel Islands.

The curves illustrate how the relative comparison changes with sampling
effort. However, equalizing total survey counts does not necessarily
balance the number of events within each month.

## Month-stratified sensitivity analysis

Even within the shared months, the distribution of survey events differs
between sanctuaries.

We therefore extend the previous analysis by selecting the same number
of events within each month for both sanctuaries. The smaller available
monthly event count determines the matched sample size.

``` r
month_effort =
  shared_events |>
  count(sanctuary, month, name = "N")

month_targets =
  month_effort |>
  group_by(month) |>
  summarize(
    m = min(N),
    .groups = "drop"
  )

month_effort |>
  left_join(month_targets, by = "month") |>
  mutate(month = month.name[month]) |>
  knitr::kable(
    col.names = c(
      "Sanctuary",
      "Month",
      "Available events",
      "Events selected"
    )
  )
```

| Sanctuary       | Month     | Available events | Events selected |
|:----------------|:----------|-----------------:|----------------:|
| Channel Islands | August    |              319 |             207 |
| Channel Islands | September |              175 |             175 |
| Monterey Bay    | August    |              207 |             207 |
| Monterey Bay    | September |              330 |             175 |

For each species, we calculate its probability of not being recorded in
the randomly selected events within each month. Multiplying these
probabilities across independently sampled months gives the probability
of not recording that species in any selected event.

One minus this probability gives the probability of recording the
species at least once. Summing over species gives expected richness.

``` r
month_incidence =
  shared_fish |>
  distinct(sanctuary, month, eventID, speciesid) |>
  count(
    sanctuary, speciesid, month,
    name = "q"
  ) |>
  complete(
    nesting(sanctuary, speciesid),
    month = shared_months,
    fill = list(q = 0L)
  ) |>
  left_join(
    month_effort,
    by = c("sanctuary", "month")
  ) |>
  left_join(
    month_targets,
    by = "month"
  )

stopifnot(
  !anyNA(month_incidence$N),
  !anyNA(month_incidence$m),
  all(month_incidence$q <= month_incidence$N),
  all(month_incidence$m <= month_incidence$N)
)

stratified_summary =
  month_incidence |>
  mutate(
    log_p_absent =
      lchoose(N - q, m) - lchoose(N, m)
  ) |>
  group_by(sanctuary, speciesid) |>
  summarize(
    p_recorded = -expm1(sum(log_p_absent)),
    .groups = "drop"
  ) |>
  group_by(sanctuary) |>
  summarize(
    expected_species = sum(p_recorded),
    .groups = "drop"
  )

matched_total =
  sum(month_targets$m)

stopifnot(
  all(stratified_summary$expected_species >= 0),
  all(
    stratified_summary$expected_species <=
      shared_summary$recorded_species[
        match(
          stratified_summary$sanctuary,
          shared_summary$sanctuary
        )
      ] + 1e-8
  )
)

stratified_summary |>
  mutate(
    sampled_events = matched_total,
    expected_species = fmt(expected_species, 2)
  ) |>
  select(
    sanctuary, sampled_events, expected_species
  ) |>
  knitr::kable(
    col.names = c(
      "Sanctuary",
      "Matched survey events",
      "Expected recorded species"
    )
  )
```

| Sanctuary       | Matched survey events | Expected recorded species |
|:----------------|----------------------:|:--------------------------|
| Channel Islands |                   382 | 31.28                     |
| Monterey Bay    |                   382 | 31.38                     |

After matching 382 survey events per sanctuary across the shared months,
expected recorded richness was 31.38 in Monterey Bay and 31.28 in
Channel Islands.

The resulting absolute difference was approximately 0.10 species.

## Comparing the analytical approaches

``` r
comparison =
  bind_rows(
    richness_summary |>
      transmute(
        sanctuary,
        richness = recorded_species,
        approach = "All surveyed months",
        type = "Observed"
      ),

    shared_summary |>
      transmute(
        sanctuary,
        richness = recorded_species,
        approach = "Shared months",
        type = "Observed"
      ),

    rarefaction |>
      filter(sampled_events == max_common_events) |>
      transmute(
        sanctuary,
        richness = expected_species,
        approach = "Equal total events",
        type = "Expected"
      ),

    stratified_summary |>
      transmute(
        sanctuary,
        richness = expected_species,
        approach = "Equal events by month",
        type = "Expected"
      )
  ) |>
  mutate(
    approach = factor(
      approach,
      levels = rev(
        c(
          "All surveyed months",
          "Shared months",
          "Equal total events",
          "Equal events by month"
        )
      )
    )
  )

comparison |>
  mutate(
    y_position =
      as.numeric(approach) +
      if_else(sanctuary == mb, 0.17, -0.17)
  ) |>
  ggplot(
    aes(
      x = richness,
      y = y_position,
      color = sanctuary
    )
  ) +
  geom_point(
    aes(shape = type),
    size = 3.5
  ) +
  geom_text(
    aes(
      label = if_else(
        type == "Observed",
        fmt(richness),
        fmt(richness, 2)
      )
    ),
    hjust = -0.4,
    size = 3.5,
    show.legend = FALSE
  ) +
  scale_color_manual(values = sanctuary_colors) +
  scale_shape_manual(
    values = c("Observed" = 16, "Expected" = 17)
  ) +
  scale_y_continuous(
    breaks = 1:4,
    labels = levels(comparison$approach)
  ) +
  scale_x_continuous(
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.22))
  ) +
  labs(
    title = "The richness comparison changes with sampling effort",
    subtitle = "Observed counts and standardized expectations",
    x = "Recorded or expected number of species",
    y = NULL,
    color = NULL,
    shape = NULL,
    caption = paste(
      "Equal total events:", max_common_events,
      "| Month-matched events:", matched_total,
      "per sanctuary"
    )
  ) +
  richness_theme +
  theme(
    panel.grid.major.x = element_line(color = "grey92"),
    panel.grid.major.y = element_blank()
  )
```

![](Species_richness_files/figure-gfm/sensitivity-plot-1.png)<!-- -->

## Discussion and limitations

Monterey Bay recorded more fish species overall, but the richness gap
decreased from 6 species to 1 when the comparison was restricted to
shared months.

Channel Islands had higher mean recorded richness per survey event. The
two rarefaction analyses also yielded similar expected richness between
sanctuaries under their respective sampling schemes. Because the
analyses use different sample sizes, their differences cannot be
attributed solely to monthly matching.

Our findings highlight the importance of survey coverage when comparing
recorded biodiversity. However, the data represent selected survey
locations in 2018, and standardizing event counts does not account for
differences in habitat, depth, survey duration, or record retention.

These results do not establish equivalent biodiversity or identify a
definitively better sanctuary for recreational diving.
