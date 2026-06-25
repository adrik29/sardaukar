# SARDAUKAR

**S**pecies–**A**rea **R**ichness **D**ashboard: **A**nalysing **U**ndersampling in **K**ury's **A**rachnid **R**ecords

An interactive HTML/D3 dashboard for exploring the species–area relationship and the
environmental determinants of world harvestman (Arachnida: Opiliones) richness at the
country level, built on data from the World Catalogue of Opiliones (WCO-Lite).

![version](https://img.shields.io/badge/version-3.6-blue) ![countries](https://img.shields.io/badge/countries-77-green)

## What's new in v3.6

- The full model now includes **insularity** (continental / land-bridge / oceanic) as dummy
  variables, raising the explained variance to R² ≈ 0.65. The on-screen "predicted" view and
  the regression panel now use this same full model — what you see matches what is exported.
- New **"Export residual table (CSV)"** button: generates the per-country observed-vs-predicted
  table (Table 1 of the accompanying paper) directly from the tool, closing the reproducibility
  loop (data → model → table all inside the cited tool).
- Interface text updated throughout to describe the current five-component model.

## What it does

SARDAUKAR plots Opiliones species richness against environmental variables (area,
precipitation, altitudinal range, temperature) on log–log axes, fits species–area
relationships (Arrhenius power law and Gleason semi-log), and runs nested multiple
regressions reporting R² and AIC, up to the full model that adds insularity. It lets the
user switch the X-axis live, group points by climate or insularity, toggle residuals and
endemism, view an observed-vs-predicted plot of the full model, and export the residual table.

## Quick start

Open `tool/SARDAUKAR_v3.6.html` in any modern browser (double-click works). The tool has an
embedded copy of the 77-country dataset, so it runs offline. To use an edited dataset, serve
the folder over HTTP so the tool can read `data/SARDAUKAR_data.csv`.

To reproduce Table 1: open the tool and click **"Export residual table (CSV)"**.

## Contents

```
SARDAUKAR/
├── tool/    SARDAUKAR_v3.6.html         the interactive dashboard
├── data/    SARDAUKAR_data.csv          the 77-country dataset
│            residual_table.csv          observed vs predicted, per country (Table 1)
├── docs/    methodology_draft.md        analytical methods
│            residual_type_vocabulary.md  controlled vocabulary for residual interpretation
│            how_table1_is_produced.md   how the residual table is generated
├── README.md
├── LICENSE            (MIT — for the code)
├── LICENSE-data.txt   (CC-BY 4.0 — for the data)
└── CITATION.cff
```

## Data columns (`SARDAUKAR_data.csv`)

`iso`, `country`, `area_km2`, `species`, `endemic`, `climate`, `insularity`,
`isolation_km`, `elev_range_m`, `precip_mm`, `temp_c`.

Species and endemic counts derive from WCO-Lite. Insularity follows the continental-shelf
criterion (land-bridge = connected to a mainland at the Last Glacial Maximum; oceanic =
never connected). Temperature is entered linearly in the regression (it takes negative values).

## Citation

See `CITATION.cff`. Cite with the version DOI for v3.6 (minted by Zenodo on release).

## Author

Adriano B. Kury — Museu Nacional / UFRJ.

The tool was developed with the assistance of Claude (Anthropic), an AI language model, used
for code generation and statistical implementation under the direction of the author, who is
solely responsible for the scientific content, data, analyses and interpretations.

## License

Code: MIT (see `LICENSE`). Data and documentation: CC-BY 4.0 (see `LICENSE-data.txt`).
