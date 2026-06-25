# SARDAUKAR

**S**pecies–**A**rea **R**ichness **D**ashboard: **A**nalysing **U**ndersampling in **K**ury's **A**rachnid **R**ecords

An interactive HTML/D3 dashboard for exploring the species–area relationship and the
environmental determinants of world harvestman (Arachnida: Opiliones) richness at the
country level, built on data from the World Catalogue of Opiliones (WCO-Lite).

![version](https://img.shields.io/badge/version-3.5-blue) ![countries](https://img.shields.io/badge/countries-77-green)

## What it does

SARDAUKAR plots Opiliones species richness against environmental variables (area,
precipitation, altitudinal range, temperature) on log–log axes, fits species–area
relationships (Arrhenius power law and Gleason semi-log), and runs nested multiple
regressions reporting R² and AIC. It lets the user switch the X-axis live, group points
by climate or insularity, toggle residuals and endemism, and view an observed-vs-predicted
plot of the full model.

The current model (area + elevation + precipitation + temperature + insularity) explains
about 65% of the variance in richness across 77 countries.

## Quick start

Open `tool/SARDAUKAR_v3.5.html` in any modern browser (double-click works). The tool has an
embedded copy of the 77-country dataset, so it runs offline. To use an edited dataset, serve
the folder over HTTP so the tool can read `data/SARDAUKAR_data.csv`.

## Contents

```
SARDAUKAR/
├── tool/    SARDAUKAR_v3.5.html        the interactive dashboard
├── data/    SARDAUKAR_data.csv   the 77-country dataset
│            residual_table.csv          observed vs predicted, per country
├── docs/    methodology_draft.md        analytical methods
│            residual_type_vocabulary.md  controlled vocabulary for residual interpretation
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

See `CITATION.cff`. Once archived on Zenodo, cite with the version DOI.

## Author

Adriano B. Kury — Museu Nacional / UFRJ.

The tool was developed with the assistance of Claude (Anthropic), an AI language model, used
for code generation and statistical implementation under the direction of the author, who is
solely responsible for the scientific content, data, analyses and interpretations.

## License

Code: MIT (see `LICENSE`). Data and documentation: CC-BY 4.0 (see `LICENSE-data.txt`).
