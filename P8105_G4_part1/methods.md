# Data acquisition and quality checks

We downloaded 2018 ray-finned fish records from the PISCO Kelp Forest Community Surveys through OBIS. We used two search rectangles near the Monterey Peninsula and Santa Cruz Island. We kept the OBIS record ID, provider occurrence ID, survey event ID, species, date, location, coordinates, and depth. We checked page totals, duplicate IDs, missing values, and the range of coordinates. We kept all records in a shared table for spatial matching to NOAA sanctuary boundaries.

For a conservative species-level subset, we kept records with valid coordinates, a species ID and name, and a valid presence status. We required at least one positive individual count, wet weight, or fish length. We linked length measurements from the provider's extended measurement table to the OBIS records using the provider occurrence ID. Records with missing depth could still enter this subset. This working rule can miss observed fish without measurements. Sampling coverage varies across sites and months. All counts below refer to the search rectangles before the final boundary match.

The full extract contained 144,715 occurrence rows from 1,250 distinct survey event IDs. The working species-level subset contained 9,813 rows. A row can represent the same species as another row in the same survey. All source rows in the extract were labelled present and none had a positive individual count. We counted distinct event IDs in the full extract to describe the distribution of sampling. Monterey Peninsula sites had survey records from July through September. Santa Cruz Island sites had records from August through October. August and September were the only months represented in both areas. Depth was available for 3,169 of 4,688 review records near Monterey and 4,143 of 5,125 near Santa Cruz Island.

As a geographic check, we compared each distinct survey coordinate with the corresponding NOAA sanctuary polygon using the R package `sf`. All 26 Monterey coordinates intersected the Monterey Bay sanctuary polygon, and all 24 Santa Cruz Island coordinates intersected the Channel Islands sanctuary polygon. The geographic inference applies to these surveyed locations in 2018. The survey design and uneven coverage limit what we can infer about a recreational diver’s chance of seeing a particular fish.

## Data sources

Carr MH, Caselle JE, Malone DP, Parsons-Field A, Seeto KD (2026). PISCO Kelp Forest Community Surveys. PISCO MN. CC BY 4.0. See the provider's data-use and notification guidance in scope/source_metadata.json. https://doi.org/10.6085/AA/PISCO_kelpforest.1.11

OBIS dataset 730e0918-43bb-496a-8126-f3a5849316fe. Taxon 10194 (Actinopterygii). The two first-page queries are in scope/*.url. Each subsequent page uses the last returned OBIS ID as its cursor. https://portal.obis.org/dataset/730e0918-43bb-496a-8126-f3a5849316fe

The publisher archive used for the positive-length lookup is dated August 3, 2026 (EML v1.2). The lookup includes positive length, minimum length, or maximum length in the fish occurrence extension for the selected year. The retained IDs are found in scope/positive_length_ids.csv. https://ipt-obis.gbif.us/resource?r=pisco_kelp_forest_survey

NOAA Office of National Marine Sanctuaries. Sanctuary boundary files. https://sanctuaries.noaa.gov/library/imast_gis.html

The Monterey query returned 83,208 records from 729 survey events. The Santa Cruz Island query returned 61,507 records from 521 events. The conservative species-level subset contained 4,688 and 5,125 records, respectively. Neither query returned a duplicate provider occurrence ID.
