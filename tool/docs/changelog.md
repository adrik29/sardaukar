# Changelog

All notable changes to SARDAUKAR are documented here.
The concept DOI 10.5281/zenodo.20838413 always resolves to the latest version.

## [3.9] — 2026-06

This release adds the research-effort dimension and a set of free-exploration modules, and
substantially expands and re-grounds the dataset. It is the version accompanying the manuscript.

### Added
- **Research-effort variable** (`research_effort`, ordinal 1–5): an expert-elicitation estimate of
  collecting and taxonomic effort per country, with an a priori 5-category rubric (see README). Enters
  the tool as an exploratory, conceptually separate predictor, never merged into the environmental model.
- **Free scatter module**: any variable against any other, with automatic log axes, regression line and
  Pearson r.
- **Model builder module**: toggle each predictor on/off with live R² and adjusted R²; insularity is
  handled correctly as two dummy terms.
- **Correlation matrix module**: Pearson correlations across all variables.
- **PCA enhancements**: two new colour modes (climate × insularity, research effort) and an option to
  include research effort as a sixth variable in the PCA computation.
- **"Effort in prediction" toggle** on the main chart: switches the full-model prediction (and hence the
  residuals and the residual table) between the environment-only model and the model that includes
  research effort.
- **Research effort as a main-chart x-axis option**.
- **Residual shown on hover**: each country's observed/predicted ratio and log residual, updating with
  the effort toggle.

### Changed
- **Dataset expanded and re-grounded to 142 countries** with documented provenance for every variable
  (see README). Ruggedness now uses the Terrain Ruggedness Index (Nunn & Puga 2012) instead of
  altitudinal amplitude. Climate is a visual-only classification, not a model term. Forest cover is
  retained for visualisation/PCA only (redundant with precipitation).
- **Colour palettes** harmonised across all modules: a semantic climate palette (Tropical green,
  Temperate gold, Medit/Dry red, Cold icy-blue) and a 9-group Climate × Insularity palette in which
  hue encodes climate and oceanic islands are rendered lighter.
- **Legend counts** now show the true number of countries per group (previously groups with a single
  country could display "n=0" because a regression line needs at least two points).

### Fixed
- Corrected the ISO-2 / ISO-3 handling for the four most diverse countries (Brazil, Venezuela,
  Indonesia, USA), whose consolidated totals were held under ISO-2 codes while residual no-locality
  records sat under ISO-3 codes.

### Notes on rejected variables (these are findings, not omissions)
- **Forest cover**: redundant with precipitation (r ≈ 0.64); kept out of the model.
- **Karst / carbonate cover**: tested and removed; essentially uncorrelated with epigean richness.
- **NDVI, aridity indices**: rejected as not meaningfully aggregable to the country level or measuring
  productivity rather than habitat.

## [3.7] — 2026 (previous public release)
- Last public release prior to the research-effort work. Environmental SAR dashboard with multiple
  regression, residual table and PCA over the environmental variables.
- Zenodo version DOI: 10.5281/zenodo.20937453

## [3.6]
- Zenodo version DOI: 10.5281/zenodo.20844724
