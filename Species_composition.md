Which fish did the two sanctuaries share?
================
Songyao Wang (sw4154)

The 2018 surveys recorded **51 fish species** across the Monterey
Peninsula and Santa Cruz Island sites. **19 were recorded in both
areas.** Even among those shared species, the fish that appeared most
often differed sharply between the two locations.

## How much did the species lists overlap?

| Recorded at          | Species |
|:---------------------|--------:|
| Monterey Bay only    |      19 |
| Both sanctuaries     |      19 |
| Channel Islands only |      13 |

Monterey Bay surveys recorded 38 species and Channel Islands surveys
recorded 32. The **Jaccard similarity** was 37.3%, calculated as the
number of shared species divided by the number recorded in either area.
Each species counts once, regardless of how often it was recorded.

Monterey Bay surveys ran from July through September and Channel Islands
surveys from August through October. Restricting both areas to **August
and September** gave a similar result. The surveys shared 18 of 47
species (38.3%). This comparison aligns the months but leaves
differences in sites and survey effort.

## Which fish appeared most often?

We counted a species once per survey event, even when the survey
included multiple records for that species. Each percentage uses **all
events** in that area as its denominator, including events with no
retained fish records. Several species can occur in one event, so
percentages need not sum to 100%.

<img src="Species_composition_files/figure-gfm/composition-heatmap-1.png" alt="Survey-event percentages for 15 species. Blue rockfish were recorded more often in Monterey Bay and kelp bass more often in the Channel Islands." width="100%" />

**Blue rockfish** (*Sebastes mystinus*) appeared in 60.8% of Monterey
Bay events and 3.1% of Channel Islands events. **Kelp bass**
(*Paralabrax clathratus*) showed the reverse pattern, appearing in 60.3%
of Channel Islands events but only 0.1% of Monterey Bay events.
**Señorita** (*Oxyjulis californica*) appeared in 28.1% of Monterey Bay
events and 35.1% of Channel Islands events.

Two species among those recorded only in the Channel Islands samples
were *Halichoeres semicinctus* and *Hypsypops rubicundus*. Examples
recorded only in the Monterey Bay samples included *Sebastes melanops*
and *Hexagrammos decagrammus*.

## Did the contrast persist across depths?

We split events at 10 m to compare two well-sampled depth ranges. This
exploratory cutoff has no assumed biological significance. Events with
missing depth contribute to the overall results above and are excluded
only from this comparison.

| Sanctuary       | Under 10 m | 10 m or deeper | Missing depth | Depth recorded |
|:----------------|-----------:|---------------:|--------------:|:---------------|
| Channel Islands |        228 |            197 |            96 | 81.6%          |
| Monterey Bay    |        339 |            158 |           232 | 68.2%          |

<img src="Species_composition_files/figure-gfm/composition-depth-1.png" alt="Comparison of the eight leading species by depth. Blue rockfish and kelp bass show the same geographic contrast in each depth range." width="100%" />

Blue rockfish appeared more frequently in Monterey Bay in both depth
ranges. In surveys under 10 m, the percentages were 63.7% in Monterey
Bay and 1.8% in the Channel Islands. At 10 m or deeper, they were 51.9%
and 5.6%, respectively. The only Monterey Bay event with kelp bass
lacked depth information, which explains the two zeros for that species
in the depth plot. Because depth was missing more often in Monterey Bay,
these comparisons may differ from what we would see with complete depth
data.

## What can a diver take away?

The two areas shared several fish species, yet their most frequently
recorded fish differed. The comparisons describe the surveyed kelp
forest sites in 2018. Survey timing, site selection, missing depth and
the team’s requirement for a positive measurement can all affect which
species appear in the data. An unrecorded species may still occur
locally. Survey percentages do not measure fish abundance or predict the
chance of seeing a species on a recreational dive.

## Data and methods

We used the team’s cleaned [PISCO Kelp Forest Community
Surveys](https://doi.org/10.6085/AA/PISCO_kelpforest.1.11) data (Carr et
al., CC BY 4.0), accessed through
[OBIS](https://portal.obis.org/dataset/730e0918-43bb-496a-8126-f3a5849316fe).
The team checked site coordinates against [NOAA sanctuary
boundaries](https://sanctuaries.noaa.gov/library/imast_gis.html). Common
names follow [Reef Check
California](https://caseagrant.ucsd.edu/sites/default/files/SCMPA-21-Final-Report_0_0.pdf#page=59).

We used species IDs to compare ray-finned fish lists. The 9,813 retained
rows represented 3,859 distinct species–event pairs. Of 1,250 survey
events, 177 had no retained records. Event percentages give each survey
equal weight and do not account for repeated sampling at the same site.

## Full species list

Counts show the number of survey events with at least one retained
record of each species. “Only” refers to the two samples compared here.

| Species | Family | Recorded at | Monterey Bay | Channel Islands |
|:---|:---|:---|---:|---:|
| Bodianus pulcher | Labridae | Both | 16 | 218 |
| Brachyistius frenatus | Embiotocidae | Both | 62 | 60 |
| Chromis punctipinnis | Pomacentridae | Both | 8 | 241 |
| Embiotoca jacksoni | Embiotocidae | Both | 55 | 138 |
| Embiotoca lateralis | Embiotocidae | Both | 170 | 19 |
| Girella nigricans | Kyphosidae | Both | 1 | 85 |
| Hypsurus caryi | Embiotocidae | Both | 11 | 2 |
| Oxyjulis californica | Labridae | Both | 205 | 183 |
| Oxylebius pictus | Hexagrammidae | Both | 195 | 68 |
| Paralabrax clathratus | Serranidae | Both | 1 | 314 |
| Phanerodon vacca | Embiotocidae | Both | 112 | 48 |
| Rhacochilus toxotes | Embiotocidae | Both | 5 | 14 |
| Sebastes atrovirens | Sebastidae | Both | 158 | 53 |
| Sebastes carnatus | Sebastidae | Both | 72 | 7 |
| Sebastes caurinus | Sebastidae | Both | 19 | 4 |
| Sebastes chrysomelas | Sebastidae | Both | 100 | 5 |
| Sebastes mystinus | Sebastidae | Both | 443 | 16 |
| Sebastes rastrelliger | Sebastidae | Both | 7 | 3 |
| Sebastes serriceps | Sebastidae | Both | 7 | 15 |
| Anisotremus davidsonii | Haemulidae | Channel Islands only | 0 | 5 |
| Balistes polylepis | Balistidae | Channel Islands only | 0 | 1 |
| Caulolatilus princeps | Malacanthidae | Channel Islands only | 0 | 24 |
| Cheilotrema saturnum | Sciaenidae | Channel Islands only | 0 | 2 |
| Gymnothorax mordax | Muraenidae | Channel Islands only | 0 | 6 |
| Halichoeres semicinctus | Labridae | Channel Islands only | 0 | 164 |
| Heterostichus rostratus | Clinidae | Channel Islands only | 0 | 57 |
| Hypsypops rubicundus | Pomacentridae | Channel Islands only | 0 | 149 |
| Medialuna californiensis | Scorpididae | Channel Islands only | 0 | 90 |
| Scorpaena guttata | Scorpaenidae | Channel Islands only | 0 | 2 |
| Sebastes auriculatus | Sebastidae | Channel Islands only | 0 | 15 |
| Sphyraena argentea | Sphyraenidae | Channel Islands only | 0 | 2 |
| Trachurus symmetricus | Carangidae | Channel Islands only | 0 | 2 |
| Anarrhichthys ocellatus | Anarhichadidae | Monterey Bay only | 1 | 0 |
| Aulorhynchus flavidus | Aulorhynchidae | Monterey Bay only | 8 | 0 |
| Cebidichthys violaceus | Cebidichthyidae | Monterey Bay only | 1 | 0 |
| Cryptacanthodes giganteus | Cryptacanthodidae | Monterey Bay only | 1 | 0 |
| Cymatogaster aggregata | Embiotocidae | Monterey Bay only | 1 | 0 |
| Hexagrammos decagrammus | Hexagrammidae | Monterey Bay only | 50 | 0 |
| Mola mola | Molidae | Monterey Bay only | 1 | 0 |
| Ophiodon elongatus | Hexagrammidae | Monterey Bay only | 26 | 0 |
| Paralichthys californicus | Paralichthyidae | Monterey Bay only | 1 | 0 |
| Phanerodon furcatus | Embiotocidae | Monterey Bay only | 1 | 0 |
| Sardinops sagax | Alosidae | Monterey Bay only | 3 | 0 |
| Scorpaenichthys marmoratus | Jordaniidae | Monterey Bay only | 16 | 0 |
| Sebastes dallii | Sebastidae | Monterey Bay only | 1 | 0 |
| Sebastes melanops | Sebastidae | Monterey Bay only | 56 | 0 |
| Sebastes miniatus | Sebastidae | Monterey Bay only | 16 | 0 |
| Sebastes nebulosus | Sebastidae | Monterey Bay only | 2 | 0 |
| Sebastes paucispinis | Sebastidae | Monterey Bay only | 6 | 0 |
| Sebastes pinniger | Sebastidae | Monterey Bay only | 6 | 0 |
| Sebastes rosaceus | Sebastidae | Monterey Bay only | 3 | 0 |
