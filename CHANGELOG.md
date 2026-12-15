# Changelog

All notable changes to SARDAUKAR are documented here.
The concept DOI 10.5281/zenodo.20838413 always resolves to the latest version.

## [4.0] — 2026-12

This release replaces the single expert research-effort score with an explicit, three-axis rubric,
updates the species data, adds the formal count-model analysis of the paper, and fixes several data
and code issues.

### Added (December 2026)
- **`analysis/`**: the R script of the paper's analysis (negative-binomial GAM, spatially blocked
  cross-validation, sensitivity analyses), its input dataset and rubric as submitted with the manuscript
  (`Supplementary Material S1.csv`, `S2.csv`), a reproducibility record (`analysis/README.md`)
  and all outputs (tables, figures, fitted models). Research effort enters these models as its two
  components, local specialist and collecting continuity, not as their 0–4 sum.
- **New panel "Formal analysis of the paper"** in the application, with the R results and observed
  vs. fitted richness per country under three count models (sortable, exportable).
- `data/paper_model_fitted_values.csv`.

### Changed (December 2026)
- The live regression panel is now labelled exploratory: it is an ordinary least-squares approximation
  on log10 richness, kept for interactive exploration, and is not the analysis reported in the paper.

### Changed
- **Research effort is now an explicit rubric** with written criteria (README): local specialist (0–2),
  collecting continuity (0–2) and access (0–2), scored for all 185 areas with recorded species.
  The models use local specialist and collecting continuity as separate predictors; access is kept
  descriptively (it adds nothing to the model of accumulated richness). The v3.9 ordinal score is
  kept as `research_effort_v39`, for comparison only.
- **Species data updated** to the Faucherium checklist of 2026-11-04 (terminal taxa). 26 countries
  changed richness (net +30 taxa), e.g. Indonesia 341 → 330, Kosovo 9 → 20.
- **Effort-related displays** (x-axis, PCA colour, model builder, tooltips, residual export) now use
  the rubric. The tooltip shows the three axes and the access reason.
- Regression table: "Full + Insularity + Effort" now means environment + local specialist +
  collecting continuity; two comparison rows added (+ access; + v3.9 score).
- The residual-table export now includes the log residual, the three effort axes and the model used.

### Fixed
- **National endemism** for the four countries subdivided into states in the source checklist
  (Brazil, Indonesia, USA, Venezuela) had been taken at state level. Corrected: Brazil 761 → 962,
  Indonesia 281 → 300, USA 196 → 256, Venezuela 322 → 367.
- **Offline fallback.** v3.9 fell back to an obsolete 77-country array in a different column order
  when `SARDAUKAR_data.csv` could not be read (e.g. opening the file from disk), producing wrong
  plots. v4.0 embeds an exact copy of the current CSV.
- Observed-vs-predicted panel text now names the model actually displayed.

### Added
- `data/research_effort_rubric_185.csv` and `.xlsx` (all 185 areas), `data/changes_vs_v3.9.csv`,
  `data/country_centroids.csv`, and `docs/` tables (model comparison, coefficients, Moran's I robustness).
- `docs/sensitivity_rescoring.md`: after a first fit, the continuity scores of Fiji (2 → 0) and Uruguay
  (2 → 1) were revised; the revision was prompted by their residuals and is documented with the first-pass fit
  (R² 0.715, AIC 41.8; final R² 0.752, AIC 22.1).

## [3.9] — 2026-06
- Research-effort variable (ordinal 1–5, expert elicitation); free scatter, model builder, correlation
  matrix; PCA colour modes; dataset expanded to 142 countries with documented provenance.
- Zenodo version DOI: 10.5281/zenodo.21012051

## [3.7] — 2026
- Zenodo version DOI: 10.5281/zenodo.20937453

## [3.6]
- Zenodo version DOI: 10.5281/zenodo.20844724
