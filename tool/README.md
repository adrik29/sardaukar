# SARDAUKAR

**S**pecies–**A**rea **R**ichness **D**ashboard: **A**nalysing **U**ndersampling in **K**ury's **A**rachnid **R**ecords

SARDAUKAR is a standalone, interactive HTML application for exploring the global, country-level
diversity of harvestmen (Arachnida: Opiliones). It reads an editable CSV, fits the species–area
relationship and multivariate richness models live in the browser, and lets the user explore how
environmental variables and research effort shape the **recorded** richness of each country.

It accompanies the manuscript *Harvestmen of the world, revisited: an updated country-level
checklist of Opiliones with notes on the species–area relationship and the global structure of
their diversity* (Kury, Kury & Oliveira, in prep.).

No installation, no server, no build step: open `SARDAUKAR_v3_9_working.html` in a browser, with
`SARDAUKAR_data.csv` in the same folder.

---

## What it does

- **Species–area relationship** (Arrhenius power and Gleason semi-log models), per group, with z, c, R² and n.
- **Free scatter**: plot any variable against any other, with automatic log axes, regression line and Pearson r.
- **Model builder**: toggle predictors on and off and watch R² / adjusted R² update live.
- **Correlation matrix** across all variables.
- **PCA biplot** of the environmental variables, with five colour modes (climate, climate × insularity,
  insularity, model residual, research effort) and an option to include research effort as a sixth variable.
- **Residual analysis**: each country's observed/predicted ratio, with an option to include research
  effort in the predictive model and see the residuals shrink.
- **Per-country residual table**, exportable as CSV.

---

## The dataset (`SARDAUKAR_data.csv`)

142 countries, each with at least five recorded valid species of Opiliones (the threshold below which
the observed/predicted ratio becomes unstable). Small continental or land-bridge territories below a
minimum area are excluded as politically delimited subsets of a larger landmass; oceanic islands are
retained irrespective of area, as the island itself is the biogeographic unit.

| Column | Meaning | Source |
|---|---|---|
| `iso` | ISO 3166-1 alpha-3 code | — |
| `country` | country name | — |
| `species` | valid recorded species richness | WCO-Lite (World Catalogue of Opiliones) |
| `endemic` | country-endemic species | WCO-Lite |
| `climate` | one of four visual classes (Tropical / Temperate / Medit-DryCont / Cold) | derived (see below) |
| `insularity` | Continental / LandBridge / Oceanic | authors (continental-shelf / LGM criterion) |
| `ruggedness_m` | Terrain Ruggedness Index | Nunn & Puga (2012), from Riley et al. (1999), GTOPO30 |
| `area_km2` | land area | World Bank, indicator AG.LND.TOTL.K2 (FAO) |
| `precip_mm` | mean annual precipitation 1991–2020 | World Bank CCKP, CRU TS 4.09 |
| `temp_c` | mean annual temperature 1991–2020 | World Bank CCKP, CRU TS 4.09 |
| `forest_pct` | forest cover | FAO FRA 2025 |
| `research_effort` | ordinal 1–5 estimate of study effort | authors (expert elicitation, see below) |

### Provenance notes

- **Species / endemic**: extracted from WCO-Lite, the authors' continuously curated taxonomic
  database, restricted to valid, localised species.
- **Area**: World Bank land area. Five territories absent from the World Bank series were supplemented
  from standard sources (Taiwan, French Guiana, Kosovo, Martinique, Réunion).
- **Ruggedness**: country mean Terrain Ruggedness Index (Nunn & Puga 2012), preferred over altitudinal
  amplitude because it reflects the dispersion of relief across the whole territory rather than the
  single highest point. Two small mountainous states (Montenegro, Kosovo) were estimated.
- **Temperature / precipitation**: national aggregations of the 1991–2020 CRU TS 4.09 climatology
  via the World Bank Climate Change Knowledge Portal. Kosovo approximated from neighbours.
- **Forest**: FAO Forest Resources Assessment 2025. Used for visualisation and PCA only; it is **not**
  a model predictor (it is redundant with precipitation, r ≈ 0.64).
- **Climate**: four classes assigned by a temperature/precipitation rule, used for visual grouping only,
  **not** entered in any model.
- **Insularity**: classified by the authors following the continental-shelf criterion. Land-bridge
  islands sat on shallow shelves connected to a mainland at the Last Glacial Maximum; oceanic islands
  were never so connected.

---

## The research-effort variable

Recorded richness reflects not only the true diversity of a fauna but also how thoroughly it has been
collected and described. To represent this, each country was assigned an **ordinal research-effort
score from 1 to 5**, based on the documented history of harvestman collecting and taxonomic activity,
**not** on its species count. The categories were defined a priori:

| Score | Category | Definition | Anchor examples |
|---|---|---|---|
| 1 | Terra incognita | No systematic collecting; known only from incidental captures. | Laos, Bhutan |
| 2 | Colonial echo | Sampled mainly in a distant past, material abroad, no continuity or local school. | India, much of Africa |
| 3 | Sporadic modern | Discontinuous modern collecting by occasional visitors or a single researcher. | many Andean / temperate-Asian countries |
| 4 | Active school, inventory open | Living taxonomic community producing continuously, but territory too large/heterogeneous to be exhausted. | Brazil, China, Venezuela |
| 5 | Fauna exhausted | Small to medium territory surveyed exhaustively over 1–2 centuries; description curve saturated. | Germany, western Europe |

The distinction between 4 and 5 is one of **completeness, not quality**: Germany is 5 because it is
small and the inventory is effectively closed; Brazil and China are 4 because they are vast and, however
strong the local school, the inventory remains wide open. The score reflects the **current state of
knowledge** (accumulated to the present), so countries with a recent surge (e.g. China) enter at the
level they have already reached.

### Important caveat (read before reusing)

Research effort is a **human**, not environmental, predictor: it affects the *recorded* richness of a
country, not its real richness. It is therefore **not** combined with the environmental variables in a
single explanatory model; instead it is used to test, separately, how much of the variation left
unexplained by environment corresponds to study effort.

The score is **not fully independent of the response variable**, since knowledge of a country's
taxonomic literature inevitably informs the assessment of how well it has been studied. The
research-effort analysis is therefore **exploratory and heuristic**, not a formal test of an independent
predictor. The simplified 1–5 scale published here is a first approximation; refined, independent
indices (based on authors, years and density of records) are planned for a future contribution.

Current distribution of scores: 7 countries at level 1, 45 at 2, 41 at 3, 25 at 4, 24 at 5.

---

## Key results (current dataset)

- Environmental model (area + ruggedness + precipitation + temperature + insularity): **R² ≈ 0.44**,
  precipitation the strongest predictor (the moisture dependence of harvestman physiology).
- Adding research effort: **R² ≈ 0.75**. Research effort alone explains about **34%** of the
  environmental model's residual.
- In the PCA, research effort loads almost alone on a second axis, largely orthogonal to the
  environmental variables: it is an independent dimension, not a restatement of the environment.

These figures support the manuscript's central point: country-level recorded richness is governed as
much by how thoroughly a country has been studied as by its environment, and the large model residual
is, in substantial part, the spatial signature of the Linnean and Wallacean shortfalls.

---

## Files

- `SARDAUKAR_v3_9_working.html` — the application.
- `SARDAUKAR_data.csv` — the dataset (must be in the same folder).

## How to cite

Kury, A.B. (2026) *SARDAUKAR: Species–Area Richness Dashboard — Analysing Undersampling in Kury's
Arachnid Records* (Version 3.9) [Software]. Zenodo. https://doi.org/10.5281/zenodo.XXXXXXXX

(Replace the DOI with the version DOI minted for this release. The concept DOI
10.5281/zenodo.20838413 always resolves to the latest version.)

## License

- **Software** (the `tool/` folder): MIT License (see `LICENSE`).
- **Data** (the `data/` folder): Creative Commons Attribution 4.0 International (CC BY 4.0;
  see `LICENSE-data.txt`).

The data aggregate third-party sources, each under its own terms; please credit them when reusing
(see the provenance table above and `LICENSE-data.txt`).
