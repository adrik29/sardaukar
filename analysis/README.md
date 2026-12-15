# Reproducibility record — country-level analysis of recorded harvestman richness

This folder is the reproducibility package of the country-level analysis of recorded harvestman
(Opiliones) richness reported in the accompanying manuscript. It fixes the exact analytical inputs,
research-effort scores, executable workflow, supporting tables and figures. The response is
**recorded** terminal-taxon richness, not estimated true richness.

## Reproducibility statement

All analyses were conducted in R 4.5.3 with a fixed-seed workflow (seed 20261117). The script reads
the frozen 142-unit analytical dataset, validates its required variables, defines the five spatial
cross-validation blocks, fits negative-binomial generalized additive models and sensitivity models,
and writes model objects, out-of-block predictions, tables, diagnostic outputs and high-resolution
figures. The distributional inventory was extracted from Faucherium, the taxonomically curated public
companion to the World Catalogue of Opiliones (https://doi.org/10.5281/zenodo.22115566); the frozen
copy of 4 November 2026 separates this analysis from later catalogue updates.

The outputs in `harvestmen_country_richness_output/` were regenerated from the files in this folder
with the command below, and are identical to the values reported in the manuscript.

## Contents

| File or folder | Role | Contents |
|---|---|---|
| `Supplementary Material S1.csv` | Frozen analytical dataset | 142 country-level units: recorded richness, endemism, covariates, research-effort components and centroids. |
| `Supplementary Material S2.csv` | Research-effort rubric | Scores and explicit rubric definitions for all 185 country-level units with recorded species. |
| `Harvestmen_country_richness_analysis.R` | Complete R workflow | Executable script (Supplementary Material S3 of the manuscript). |
| `harvestmen_country_richness_output/tables/` | Tabular results | `Table_1_…`, `Table_2_…` (main text), `Supplementary_Table_S1_…` to `S5_…`, and the `Data_…` files (out-of-block predictions, per-fold errors, fitted values per country, smooth terms, effort sensitivities). |
| `harvestmen_country_richness_output/figures/` | Figures | `Fig1`–`Fig3` (main text) and diagnostic figures `FigS1` (residual map) and `FigS2` (observed vs. fitted). |
| `harvestmen_country_richness_output/models/` | Fitted models | R model objects (`.rds`) of all fitted models. |
| `harvestmen_country_richness_output/data/` | Provenance | Analytical dataset as read by the script, spatial cross-validation blocks, provenance note and R session information. |

## Column dictionary

**Supplementary Material S1.csv** (one row per country-level unit)

| Column | Meaning |
|---|---|
| `iso` | ISO 3166-1 alpha-3 code |
| `country` | Country or territory |
| `species` | Recorded terminal taxa (Faucherium, 4 Nov 2026) |
| `endemic` | Terminal taxa recorded only from this unit |
| `area_km2` | Land area, km² (World Bank) |
| `ruggedness_m` | Terrain Ruggedness Index, m (Nunn & Puga 2012) |
| `precip_mm` | Mean annual precipitation, mm (CRU TS 4.09) |
| `temp_c` | Mean annual temperature, °C (CRU TS 4.09) |
| `insularity` | Continental, LandBridge or Oceanic |
| `climate` | Broad climate class (descriptive; not used in the models) |
| `local_specialist` | Rubric score 0–2 |
| `collecting_continuity` | Rubric score 0–2 |
| `effort_index` | `local_specialist` + `collecting_continuity` (0–4; sensitivity analyses only) |
| `lat`, `lon` | Centroid coordinates, decimal degrees |

**Supplementary Material S2.csv** (one row per area with recorded species): `iso`, `country`, `species`,
`endemic`, the three rubric scores (`local_specialist`, `collecting_continuity`, `access`, each 0–2;
access is descriptive and not used in the models), `effort_index`, `access_reason` (conflict, security,
infrastructure, legal, bureaucracy, remoteness, uncertain), `access_basis` (expert judgement or
literature/regulations), and the text of the rubric level assigned on each axis.

## How to regenerate the analysis

1. Install R (≥ 4.5) and the packages listed by the script: readr, dplyr, tidyr, purrr, stringr,
   tibble, ggplot2, scales, viridis, patchwork, mgcv, spdep, spatialreg, maps, broom and ggrepel.
2. From this folder, run:

   ```
   Rscript Harvestmen_country_richness_analysis.R --project-dir . --input "Supplementary Material S1.csv"
   ```

3. The script creates `harvestmen_country_richness_output/` with the fitted models,
   cross-validation predictions, spatial blocks, tables, figures and session information.

## Figures

- **Fig1** — Global distribution of recorded harvestman richness: one point per country-level unit at
  its centroid, coloured by the number of terminal taxa recorded in Faucherium.
- **Fig2** — Out-of-block predictive performance of the candidate models under five-fold spatially
  blocked cross-validation: pooled RMSE of log recorded richness, with the range among the five blocks.
- **Fig3** — Conditional associations between recorded richness and (a) log area, (b) log terrain
  ruggedness, (c) the temperature–precipitation surface and (d) the two research-effort components, in
  the spatial negative-binomial model, with non-focal covariates at typical values and the residual
  spatial field excluded.
- **FigS1** (diagnostic) — Geographic distribution of Pearson residuals from the spatial model; formal
  Moran's I tests are in Supplementary Table S5.
- **FigS2** (diagnostic) — Observed versus fitted recorded richness from the spatial model; colour shows
  the descriptive summed effort score only.

The diagnostic figures support model checking; they are not used to rank countries, identify hotspots
or quantify knowledge shortfalls.
