# How the residual table was produced — text for Methods + Caption

## FULL VERSION (for Materials & Methods)

### Data
Species richness and country-level endemism for 77 countries were taken from the World
Catalogue of Opiliones (WCO-Lite). For each country we compiled five predictors: land area
(km²), altitudinal range (m), mean annual precipitation (mm), mean annual temperature (°C),
and insularity. Insularity was coded in three classes following the continental-shelf
criterion: continental (mainland), land-bridge (islands connected to a mainland at the Last
Glacial Maximum, i.e. on a shelf shallower than ~120 m) and oceanic (never connected).

### Model
Species richness was modelled with a multiple linear regression on log10-transformed
variables (species, area, altitudinal range and precipitation log-transformed; temperature
entered untransformed because it takes negative values), with insularity included as dummy
variables (continental as the reference level). The fitted model was:

  log10(species) ~ log10(area) + log10(elev_range) + log10(precip) + temp + insularity

across all 77 countries. This model explained about 65% of the variance in richness
(R² ≈ 0.65; adjusted R² ≈ 0.62).

### Residuals (the table)
For each country we computed the predicted richness from the fitted model and expressed the
departure from prediction as the ratio of observed to predicted species number
(obs/pred = observed richness ÷ back-transformed predicted richness). Values >1 indicate
countries richer than predicted for their environmental and insular profile; values <1,
poorer than predicted. The residual is equivalently expressible as log10(obs/pred); the
ratio is reported for readability. Countries were ranked by this ratio. The interpretive
"residual type" assigned to each country is a qualitative reading of the departure along two
axes — a knowledge axis (degree of taxonomic documentation) and a biological axis (habitat
suitability, insular endemism, evolutionary radiation, etc.) — and is descriptive, not an
output of the regression.

### Reproducibility
The dataset and the interactive tool used to explore these relationships (SARDAUKAR) are
archived at Zenodo (concept DOI 10.5281/zenodo.20838413, which resolves to the latest version;
cite the version DOI of the specific release used).

---

## SHORT VERSION (for the table caption)

Predicted richness from a multiple regression of log10(species richness) on log10(area),
log10(altitudinal range), log10(precipitation), mean temperature (linear) and insularity
(dummy variables; continental as reference), across 77 countries (R² ≈ 0.65). The obs/pred
ratio is observed richness divided by predicted richness: >1 = richer than predicted,
<1 = poorer than predicted. "Residual type" is a qualitative interpretation of each
departure (knowledge axis + biological axis), not a regression output. Endemic = country-
endemic species; %End = percentage endemic. Data from WCO-Lite; tool archived at Zenodo
(DOI 10.5281/zenodo.20838413).

---

## NOTE — model alignment (decide before submission)
The published SARDAUKAR v3.5 interface displays the 4-variable environmental regression
(area + elevation + precipitation + temperature; R² ≈ 0.59) in its main view, with
insularity available as a grouping. The residual TABLE uses the extended model that ALSO
includes insularity (R² ≈ 0.65). For a coherent paper either:
 (a) describe the table's model (with insularity, R²=0.65) in Methods — as written above —
     and note the tool offers the environmental-only view interactively; OR
 (b) make the tool export the residual table from the same model, eliminating any mismatch.
Recommended: (a) now (text already handles it); (b) as a future tool improvement.
