# SARDAUKAR

**S**pecies–**A**rea **R**ichness **D**ashboard: **A**nalysing **U**ndersampling in **K**ury's **A**rachnid **R**ecords

SARDAUKAR is a standalone, interactive HTML application for exploring the global, country-level
diversity of harvestmen (Arachnida: Opiliones). It fits the species–area relationship and
multivariate richness models live in the browser, and lets the user explore how environmental
variables and research effort shape the **recorded** richness of each country.

It accompanies a manuscript on the environmental and research-effort correlates of recorded harvestman richness worldwide (in review).

No installation, no server, no build step: open `tool/SARDAUKAR_v4.0.html` in a browser. It reads
`SARDAUKAR_data.csv` from the same folder; if the file cannot be read (e.g. when opened directly
from disk), it uses an identical embedded copy.

---

## What it does

- **Species–area relationship** (Arrhenius power and Gleason semi-log models), per group, with z, c, R² and n.
- **Multiple regression** table of nested models, from area alone to environment + research effort.
- **Observed vs. predicted** view, with a toggle between the environmental model and the model that adds research effort.
- **Free scatter**: any variable against any other, with automatic log axes, regression line and Pearson r.
- **Model builder**: toggle each predictor (including each research-effort axis) and watch R² update.
- **Correlation matrix** across all variables.
- **PCA biplot** of the environmental variables, with five colour modes and an option to include research effort.
- **Per-country residual table**, exportable as CSV.
- **Formal analysis of the paper**: results of the negative-binomial count models fitted in R
  (cross-validation, coefficients, effort codings, residual autocorrelation) and observed vs. fitted
  richness for every country, sortable and exportable.

---

## The dataset (`data/SARDAUKAR_data.csv`)

142 countries with at least five recorded valid species of Opiliones (the threshold below which the
observed/predicted ratio becomes unstable). Two small continental territories (Andorra, Malta) are
excluded as politically delimited subsets of a larger landmass; oceanic islands are retained
irrespective of area.

| Column | Meaning | Source |
|---|---|---|
| `iso` | ISO 3166-1 alpha-3 code (KOS for Kosovo) | — |
| `country` | country name | — |
| `species` | recorded terminal taxa (species + subspecies of polytypic species) | Faucherium checklist, 2026-11-04 (from WCO-Lite) |
| `endemic` | taxa recorded from this country only | Faucherium, 2026-11-04 |
| `climate` | four visual classes (Tropical / Temperate / Medit-DryCont / Cold) | derived from temperature and precipitation |
| `insularity` | Continental / LandBridge / Oceanic | authors (continental-shelf / LGM criterion) |
| `ruggedness_m` | Terrain Ruggedness Index | Nunn & Puga (2012), from Riley et al. (1999), GTOPO30 |
| `area_km2` | land area | World Bank, AG.LND.TOTL.K2 (FAO) |
| `precip_mm` | mean annual precipitation 1991–2020 | World Bank CCKP, CRU TS 4.09 |
| `temp_c` | mean annual temperature 1991–2020 | World Bank CCKP, CRU TS 4.09 |
| `forest_pct` | forest cover | FAO FRA 2025 (visualisation and PCA only) |
| `local_specialist` | 0–2 | research-effort rubric (authors) |
| `collecting_continuity` | 0–2 | research-effort rubric (authors) |
| `access` | 0–2 | research-effort rubric (authors) |
| `access_reason` | conflict · security · infrastructure · legal · bureaucracy · remoteness · uncertain | authors |
| `research_effort` | effort index = local_specialist + collecting_continuity (0–4) | derived |
| `research_effort_v39` | single expert ordinal score used in v3.9 (1–5), kept for comparison | authors |

The full rubric for all 185 areas with recorded species (including those below the five-species
threshold) is in `data/research_effort_rubric_185.csv` and `data/research_effort_rubric.xlsx`.

---

## The research-effort rubric

Recorded richness reflects not only the real fauna but also how thoroughly it has been collected and
described. Version 4.0 replaces the single 1–5 expert score of v3.9 with three axes, each scored 0–2
under written criteria. Scores describe effort **accumulated to date**, not future potential.

**Local specialist**
0 = no resident specialist, or a single isolated publication ·
1 = resident(s) publishing occasionally, or resident specialists in the past but none currently active ·
2 = continuous local production on the national fauna (an active community, or a single highly productive resident professional).

**Collecting continuity** (regardless of who collects)
0 = isolated works only ·
1 = at least one period of concentrated work on the country's fauna, later interrupted (e.g. colonial-era programmes), or intermittent work ·
2 = continuous work up to the present.

**Access** (for whoever actually works there: resident specialists if present, otherwise foreign researchers)
0 = collecting impracticable (armed conflict, lack of infrastructure, or legislation that blocks it in practice) ·
1 = possible but with substantial bureaucracy or risk ·
2 = no significant barrier.

The **effort index** used in plots is local specialist + collecting continuity (0–4). In the models
the two axes enter separately. Access is recorded descriptively: it does not improve the model of
accumulated richness (see below), as expected for a variable that describes present-day conditions.

### Caveat (read before reusing)

Research effort is a **human** predictor: it affects the recorded richness of a country, not its real
richness. The scores were assigned by the authors from their knowledge of the collecting history and
literature of each country, under the written criteria above; they are therefore not fully
independent of the response variable (Spearman ρ between the effort index and species richness =
0.67). The analysis involving effort is exploratory and should be read as associative.

---

## Formal analysis (reported in the paper)

The statistics reported in the accompanying manuscript come from an R analysis included in this release
(`analysis/`), not from the regressions that the HTML page computes live. The page shows its results in
the panel **Formal analysis of the paper**; the values there are copied from the R outputs and do not
change with the page's controls.

- **Response**: recorded number of terminal taxa per country, modelled as a count
  (negative-binomial generalized additive model, `mgcv`).
- **Predictors**: log area, log terrain ruggedness, a joint temperature × precipitation surface,
  insularity, and the two research-effort axes **entered separately** (local specialist and collecting
  continuity, 0–2 each). The full model adds a smooth spatial field on country coordinates.
- **Model comparison**: five-fold spatially blocked cross-validation (blocks from k-means on
  unit-sphere coordinates); errors reported on the log and count scales.
- **Sensitivity analyses**: five codings of research effort (including the 0–4 sum), continental
  countries only, and an error-SAR model on log(1 + richness).

| Model | RMSE of log richness (out of block) | Deviance explained |
|---|---|---|
| Area only | 1.16 | — |
| Environment | 1.06 | — |
| Environment + effort | **0.72** | 80.5% |
| Environment + effort + spatial field | 0.94 | 82.3% |

Full model (environment + effort + spatial field), rate ratios (95% CI): area 1.76 per SD (1.54–2.02);
ruggedness 1.15 per SD (1.03–1.28); collecting continuity 2.29 per level (1.93–2.73); local specialist
1.14 per level (0.97–1.33, no clear additional association); insularity not distinguishable from
continental. Entering the two effort axes separately is strongly preferred over their sum
(ΔAIC = 21.9 between otherwise identical models). All tables, figures and fitted models are in
`analysis/harvestmen_country_richness_output/`; observed and fitted richness per country under the
three count models are also in `data/paper_model_fitted_values.csv`.

**To reproduce** (R ≥ 4.5; packages listed at the top of the script; outputs here were produced with
R 4.5.3 and mgcv 1.9-4), from the repository root:

```
cd analysis
Rscript Harvestmen_country_richness_analysis.R --project-dir . --input "Supplementary Material S1.csv"
```

The script reads `analysis/Supplementary Material S1.csv` (the same 142 countries and values as
`data/SARDAUKAR_data.csv`, plus centroid coordinates) and writes
`analysis/harvestmen_country_richness_output/`. The outputs shipped here were regenerated with this
command and are identical to the values reported in the manuscript. See `analysis/README.md` for the
full reproducibility record and a column dictionary.

---

## Exploratory linear models (computed by the page)

The page fits ordinary least-squares models to log10 richness so that users can toggle predictors and
see the effect at once. They reproduce the general pattern but are not the paper's analysis.

| Model (log10 richness) | R² | adj. R² | AIC |
|---|---|---|---|
| Area only | 0.226 | 0.221 | 169.7 |
| Environment (area, ruggedness, precipitation, temperature, insularity) | 0.430 | 0.404 | 136.3 |
| Environment + local specialist + collecting continuity | **0.752** | **0.737** | **22.1** |
| … + access | 0.754 | 0.738 | 22.8 |
| Environment + v3.9 ordinal score (comparison) | 0.745 | 0.732 | 23.9 |

AIC from Gaussian log-likelihood (statsmodels). The tool reports AIC as n·ln(SSR/n) + 2(k+1), which
differs by a constant; differences between models are identical.

- In the environment + effort model, collecting continuity (β = 0.386, p < 0.001), precipitation, area,
  temperature and ruggedness (p = 0.007) are significant; local specialist is marginal (β = 0.070, p = 0.069);
  insularity terms are not. Access adds nothing (β = −0.040, p = 0.26).
- The two effort axes explain 33% of the residual variance of the environmental model.
- Spatial autocorrelation (Moran's I, 8 nearest neighbours, great-circle distances, 9,999 permutations):
  environmental-model residuals I = 0.184, p < 0.001; environment + effort residuals I = 0.041, p = 0.10;
  the effort index itself I = 0.338, p < 0.001. Robustness across 12 weighting schemes in `docs/moran_robustness.csv`.
- Species–area: Arrhenius preferred over Gleason (ΔAIC = 15.5, non-linear fits on species number); z = 0.26.
- The new rubric agrees with the v3.9 expert score (Spearman ρ = 0.75).

---

## Files

- `tool/SARDAUKAR_v4.0.html` — the application (with a copy of the data beside it).
- `analysis/` — reproducibility package of the paper: analytical dataset (`Supplementary Material S1.csv`), research-effort rubric (`Supplementary Material S2.csv`), R script
  and all outputs (tables, figures, fitted models, cross-validation blocks, session info).
- `data/SARDAUKAR_data.csv` — the analytical dataset (142 countries).
- `data/paper_model_fitted_values.csv` — observed and fitted richness per country under the three count models of the paper.
- `data/residual_table.csv` — observed/predicted per country, exploratory linear environment + effort model.
- `data/research_effort_rubric_185.csv`, `data/research_effort_rubric.xlsx` — rubric for all 185 areas.
- `data/changes_vs_v3.9.csv` — countries whose richness or endemism changed since v3.9.
- `data/country_centroids.csv` — centroids used for Moran's I (Natural Earth 1:50m map subunits).
- `docs/` — model comparison, coefficients and Moran robustness tables of the exploratory linear models.

## How to cite

Kury, A.B. (2026) *SARDAUKAR: Species–Area Richness Dashboard — Analysing Undersampling in Kury's
Arachnid Records* (Version 4.0) [Software]. Zenodo. https://doi.org/10.5281/zenodo.XXXXXXXX

(Replace with the version DOI minted for this release. The concept DOI 10.5281/zenodo.20838413 always
resolves to the latest version.)

## License

- **Software** (`tool/`, `analysis/*.R`): MIT License (see `LICENSE`).
- **Data** (`data/`): CC BY 4.0 (see `LICENSE-data.txt`). The data aggregate third-party sources,
  each under its own terms; please credit them when reusing.
