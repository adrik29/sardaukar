#!/usr/bin/env Rscript

# Country-level determinants of recorded harvestman richness.
# Complete, reproducible analysis for Supplementary Materials S1–S4.
# Supplementary-material version (7 December 2026): reads the frozen CSV.
# supplied as Supplementary Material S1. Research effort enters the primary.
# models as local specialist activity and collecting continuity (each 0–2); their sum is retained only for sensitivity analyses. Cross-validation is summarized on both log and count scales.
# Scientific interpretation
# The response is the number of RECORDED terminal taxa. A single accumulated checklist does not contain replicated detection histories, so it cannot identify detection probability and true richness separately. Research effort is therefore modeled explicitly as a knowledge covariate; this script does not claim to estimate unobserved "true" country richness.
# The residual spatial effect is not a column to manufacture in the spreadsheet.
# It is a latent spherical thin-plate smooth estimated from country coordinates after the environmental and effort predictors have been fitted.

options(stringsAsFactors = FALSE, scipen = 999)
set.seed(20261117)

## ---- 0. Arguments, folders, libraries ----
args <- commandArgs(trailingOnly = TRUE)
arg_value <- function(flag, default = NULL) {
  i <- match(flag, args)
  if (is.na(i) || i == length(args)) return(default)
  args[i + 1]
}

project_dir <- normalizePath(arg_value("--project-dir", getwd()), mustWork = FALSE)
input_csv <- normalizePath(arg_value(
  "--input", file.path(project_dir, "Supplementary Material S1.csv")
), mustWork = TRUE)
script_path <- arg_value("--script-path", file.path(project_dir, "Harvestmen_country_richness_analysis.R"))
out_dir <- file.path(project_dir, "harvestmen_country_richness_output")
for (d in c(out_dir, file.path(out_dir, "data"), file.path(out_dir, "models"),
            file.path(out_dir, "tables"), file.path(out_dir, "figures"),
            file.path(out_dir, "documents"))) {
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
}

packages <- c(
  "readr", "dplyr", "tidyr", "purrr", "stringr", "tibble",
  "ggplot2", "scales", "viridis", "patchwork", "mgcv", "spdep",
  "spatialreg", "maps", "broom", "ggrepel"
)
missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) {
  stop("Install these R packages before running the script: ",
       paste(missing, collapse = ", "), call. = FALSE)
}
invisible(lapply(packages, library, character.only = TRUE))

say <- function(...) message(sprintf(...))
theme_article <- function(base_size = 10.5) {
  ggplot2::theme_minimal(base_size = base_size) +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_line(colour = "grey90", linewidth = 0.25),
      axis.text = ggplot2::element_text(colour = "grey25"),
      axis.title = ggplot2::element_text(colour = "grey20"),
      plot.title = ggplot2::element_text(face = "bold", colour = "grey15"),
      plot.subtitle = ggplot2::element_text(colour = "grey35"),
      legend.title = ggplot2::element_text(face = "bold")
    )
}
save_jpg <- function(plot, name, width, height) {
  ggplot2::ggsave(file.path(out_dir, "figures", name), plot = plot,
                  width = width, height = height, units = "in", dpi = 600,
                  device = "jpeg", bg = "white", limitsize = FALSE)
}

## ---- 1. Read and validate the supplied analytical dataset ----
say("Reading the frozen analytical dataset from Supplementary Material S1")
required_cols <- c(
  "iso", "country", "species", "area_km2", "ruggedness_m", "precip_mm",
  "temp_c", "insularity", "effort_index", "local_specialist",
  "collecting_continuity", "lat", "lon"
)
raw <- readr::read_csv(input_csv, show_col_types = FALSE)
absent <- setdiff(required_cols, names(raw))
if (length(absent)) stop("Data_142 is missing: ", paste(absent, collapse = ", "), call. = FALSE)
if (anyDuplicated(raw$iso)) stop("Each country code must occur once.", call. = FALSE)
if (any(!is.finite(raw$species)) || any(raw$species <= 0)) stop("Species counts must be positive.", call. = FALSE)
if (any(!raw$effort_index %in% 0:4)) stop("The effort index must range from 0 to 4.", call. = FALSE)
if (any(!raw$local_specialist %in% 0:2) || any(!raw$collecting_continuity %in% 0:2)) {
  stop("Effort components must range from 0 to 2.", call. = FALSE)
}
if (any(raw$effort_index != raw$local_specialist + raw$collecting_continuity)) {
  stop("The effort index must equal local specialist + collecting continuity.", call. = FALSE)
}

# Data_142 is the supplied comparable-country sample (n = 142). It is already
# the >=5-record subset prepared by the data provider; countries outside this
# analytical frame have no matching covariate records in the archived input data.
dat <- raw |>
  dplyr::transmute(
    iso = as.character(.data$iso), country = as.character(.data$country),
    richness = as.integer(.data$species), endemic = as.integer(.data$endemic),
    area_km2 = as.numeric(.data$area_km2), ruggedness_m = as.numeric(.data$ruggedness_m),
    precipitation_mm = as.numeric(.data$precip_mm), temperature_c = as.numeric(.data$temp_c),
    insularity = factor(as.character(.data$insularity),
                         levels = c("Continental", "LandBridge", "Oceanic")),
    effort_index = as.integer(.data$effort_index),
    local_specialist = as.integer(.data$local_specialist),
    collecting_continuity = as.integer(.data$collecting_continuity),
    latitude = as.numeric(.data$lat), longitude = as.numeric(.data$lon)
  ) |>
  dplyr::mutate(
    effort_factor = factor(.data$effort_index, levels = 0:4),
    log_area = log(.data$area_km2),
    log_ruggedness = log(.data$ruggedness_m),
    log_precipitation = log(.data$precipitation_mm),
    log_area_z = as.numeric(scale(.data$log_area)),
    log_ruggedness_z = as.numeric(scale(.data$log_ruggedness)),
    temperature_z = as.numeric(scale(.data$temperature_c)),
    log_precipitation_z = as.numeric(scale(.data$log_precipitation)),
    lon_rad = .data$longitude * pi / 180,
    lat_rad = .data$latitude * pi / 180,
    x_sphere = cos(.data$lat_rad) * cos(.data$lon_rad),
    y_sphere = cos(.data$lat_rad) * sin(.data$lon_rad),
    z_sphere = sin(.data$lat_rad)
  ) |>
  dplyr::select(-.data$lon_rad, -.data$lat_rad)

if (any(!is.finite(as.matrix(dat[, c("area_km2", "ruggedness_m", "precipitation_mm", "temperature_c", "latitude", "longitude")]))) ) {
  stop("At least one analytical covariate is missing or non-finite.", call. = FALSE)
}
readr::write_csv(dat, file.path(out_dir, "data", "country_analysis_dataset.csv"))

## ---- 2. Spatial structure and model specifications ----
say("Defining spatial neighbourhoods and blocked cross-validation folds")
coords <- as.matrix(dat[, c("longitude", "latitude")])
knn6 <- spdep::knearneigh(coords, k = 6, longlat = TRUE)
nb6 <- spdep::knn2nb(knn6)
lw6 <- spdep::nb2listw(nb6, style = "W", zero.policy = TRUE)

# K-means on a 3D unit sphere avoids an artificial antimeridian discontinuity.
blocks <- stats::kmeans(scale(as.matrix(dat[, c("x_sphere", "y_sphere", "z_sphere")])),
                        centers = 5, nstart = 100)
dat$spatial_block <- factor(blocks$cluster)
readr::write_csv(dat |> dplyr::select(.data$iso, .data$country, .data$spatial_block),
                 file.path(out_dir, "data", "spatial_cv_blocks.csv"))

# Primary model: negative-binomial GAM with contemporary covariates, the two research-effort components and a penalised thin-plate residual field on unit-sphere coordinates. The two components are entered separately because the summed 0-4 index constrains them to have the same slope, a constraint the data reject (Supplementary Table S1).
f_area <- richness ~ log_area_z
f_environment <- richness ~ log_area_z +
  te(temperature_z, log_precipitation_z, k = c(4, 4)) +
  log_ruggedness_z + insularity
f_effort <- update(f_environment, . ~ . + local_specialist + collecting_continuity)
f_spatial <- update(f_effort, . ~ . + s(x_sphere, y_sphere, z_sphere, bs = "tp", k = 35))
# Alternative effort codings (sensitivity only).
f_effort_index <- update(f_environment, . ~ . + effort_index)
f_effort_continuity <- update(f_environment, . ~ . + collecting_continuity)
f_effort_local <- update(f_environment, . ~ . + local_specialist)
f_effort_factor_nonspatial <- update(f_environment, . ~ . + effort_factor)
f_effort_factor <- update(f_environment, . ~ . + effort_factor +
                            s(x_sphere, y_sphere, z_sphere, bs = "tp", k = 35))

fit_nb_gam <- function(formula, data) {
  mgcv::gam(formula, data = data, family = mgcv::nb(), method = "REML",
            select = TRUE, na.action = na.fail)
}

say("Fitting count models")
m_area <- fit_nb_gam(f_area, dat)
m_environment <- fit_nb_gam(f_environment, dat)
m_effort <- fit_nb_gam(f_effort, dat)
m_spatial <- fit_nb_gam(f_spatial, dat)
m_effort_factor <- fit_nb_gam(f_effort_factor, dat)
saveRDS(m_area, file.path(out_dir, "models", "nb_area_only.rds"))
saveRDS(m_environment, file.path(out_dir, "models", "nb_environment.rds"))
saveRDS(m_effort, file.path(out_dir, "models", "nb_environment_effort.rds"))
saveRDS(m_spatial, file.path(out_dir, "models", "nb_spatial_primary.rds"))
saveRDS(m_effort_factor, file.path(out_dir, "models", "nb_spatial_effort_factor_sensitivity.rds"))

## ---- 3. Spatially blocked predictive validation ----
say("Running five-fold spatially blocked cross-validation")
model_specs <- list(
  "Area only" = f_area,
  "Environment" = f_environment,
  "Environment + effort" = f_effort,
  "Environment + effort + spatial field" = f_spatial
)

run_blocked_cv <- function(specs) {
  purrr::imap_dfr(specs, function(formula, model_name) {
    purrr::map_dfr(levels(dat$spatial_block), function(fold) {
      train <- dat[dat$spatial_block != fold, , drop = FALSE]
      test <- dat[dat$spatial_block == fold, , drop = FALSE]
      fit <- fit_nb_gam(formula, train)
      tibble::tibble(
        model = model_name, fold = as.character(fold), iso = test$iso,
        observed = test$richness,
        predicted = pmax(as.numeric(stats::predict(fit, newdata = test, type = "response")), 1e-8)
      )
    })
  })
}
cv_predictions <- run_blocked_cv(model_specs)
# Errors on the count scale are dominated by the few richest units (above all
# Brazil), so log-scale errors, which weight proportional departures equally
# across units, are reported alongside them.
cv_fold <- cv_predictions |>
  dplyr::group_by(.data$model, .data$fold) |>
  dplyr::summarise(
    n_test = dplyr::n(),
    RMSE = sqrt(mean((.data$observed - .data$predicted)^2)),
    MAE = mean(abs(.data$observed - .data$predicted)),
    RMSE_log = sqrt(mean((log(.data$observed) - log(.data$predicted))^2)),
    MAE_log = mean(abs(log(.data$observed) - log(.data$predicted))), .groups = "drop"
  )
cv_summary <- cv_predictions |>
  dplyr::group_by(.data$model) |>
  dplyr::summarise(
    n = dplyr::n(),
    RMSE_mean = sqrt(mean((.data$observed - .data$predicted)^2)),
    MAE_mean = mean(abs(.data$observed - .data$predicted)),
    RMSE_log = sqrt(mean((log(.data$observed) - log(.data$predicted))^2)),
    MAE_log = mean(abs(log(.data$observed) - log(.data$predicted))), .groups = "drop"
  ) |>
  dplyr::left_join(
    cv_fold |>
      dplyr::group_by(.data$model) |>
      dplyr::summarise(RMSE_fold_sd = stats::sd(.data$RMSE),
                       MAE_fold_sd = stats::sd(.data$MAE), .groups = "drop"),
    by = "model"
  ) |>
  dplyr::arrange(.data$RMSE_log) |>
  dplyr::rename(RMSE = .data$RMSE_mean, MAE = .data$MAE_mean)
cv_brazil_share <- cv_predictions |>
  dplyr::group_by(.data$model) |>
  dplyr::summarise(share = sum(((.data$observed - .data$predicted)^2)[.data$iso == "BRA"]) /
                     sum((.data$observed - .data$predicted)^2), .groups = "drop")

# Prediction-level values are a reproducibility data file rather than a manuscript table. The remaining numbered tables are aligned with the supplementary-results document below.
readr::write_csv(cv_predictions, file.path(out_dir, "tables", "Data_S1_spatial_cv_predictions.csv"))
readr::write_csv(cv_fold, file.path(out_dir, "tables", "Data_spatial_cv_by_fold.csv"))
readr::write_csv(cv_summary, file.path(out_dir, "tables", "Table_1_spatial_cv_model_comparison.csv"))

## ---- 4. Residual spatial autocorrelation and sensitivity analyses ----
say("Calculating residual spatial diagnostics and robustness analyses")
moran_row <- function(fit, label) {
  mt <- spdep::moran.mc(residuals(fit, type = "pearson"), lw6, nsim = 999,
                        alternative = "two.sided", zero.policy = TRUE)
  tibble::tibble(model = label, Moran_I = unname(mt$statistic),
                 permutation_p = mt$p.value, n_permutations = 999L)
}
moran_results <- dplyr::bind_rows(
  moran_row(m_environment, "Environment"),
  moran_row(m_effort, "Environment + effort"),
  moran_row(m_spatial, "Environment + effort + spatial field")
)
readr::write_csv(moran_results, file.path(out_dir, "tables", "Supplementary_Table_S5_residual_moran_I.csv"))

# Effort-coding comparison (Supplementary Table S1): the same environmental model with
# research effort coded in five ways, without the spatial field so that codings
# are compared on equal terms.
m_effort_index <- fit_nb_gam(f_effort_index, dat)
m_effort_continuity <- fit_nb_gam(f_effort_continuity, dat)
m_effort_local <- fit_nb_gam(f_effort_local, dat)
m_effort_factor_nonspatial <- fit_nb_gam(f_effort_factor_nonspatial, dat)
coding_specs <- list(
  "Local specialist + collecting continuity (primary)" = f_effort,
  "Collecting continuity only" = f_effort_continuity,
  "Local specialist only" = f_effort_local,
  "Summed 0-4 index" = f_effort_index,
  "Summed index as five-level factor" = f_effort_factor_nonspatial
)
coding_fits <- list(m_effort, m_effort_continuity, m_effort_local, m_effort_index,
                    m_effort_factor_nonspatial)
coding_cv <- run_blocked_cv(coding_specs) |>
  dplyr::group_by(.data$model) |>
  dplyr::summarise(
    cv_RMSE = sqrt(mean((.data$observed - .data$predicted)^2)),
    cv_RMSE_log = sqrt(mean((log(.data$observed) - log(.data$predicted))^2)),
    cv_MAE_log = mean(abs(log(.data$observed) - log(.data$predicted))), .groups = "drop"
  )
effort_coding <- tibble::tibble(
  model = names(coding_specs),
  AIC = vapply(coding_fits, stats::AIC, numeric(1)),
  deviance_explained = vapply(coding_fits, function(m) summary(m)$dev.expl, numeric(1))
) |>
  dplyr::mutate(delta_AIC = .data$AIC - min(.data$AIC)) |>
  dplyr::left_join(coding_cv, by = "model")
readr::write_csv(effort_coding, file.path(out_dir, "tables", "Supplementary_Table_S1_effort_coding_comparison.csv"))
saveRDS(m_effort_index, file.path(out_dir, "models", "nb_environment_effort_index_sensitivity.rds"))

# Summed-index version of the full spatial model, kept so that the earlier single-index estimate remains documented.
m_spatial_index <- fit_nb_gam(update(f_effort_index, . ~ . +
                                       s(x_sphere, y_sphere, z_sphere, bs = "tp", k = 35)), dat)
index_coef <- as.data.frame(summary(m_spatial_index)$p.table) |>
  tibble::rownames_to_column("term") |>
  dplyr::rename(estimate = .data$Estimate, standard_error = .data$`Std. Error`,
                z = .data$`z value`, p_value = .data$`Pr(>|z|)`) |>
  dplyr::mutate(incidence_rate_ratio = exp(.data$estimate))
readr::write_csv(index_coef, file.path(out_dir, "tables", "Data_summed_index_sensitivity.csv"))

# Factor coding relaxes the ordinal-linear assumption of the summed index.
factor_coef <- as.data.frame(summary(m_effort_factor)$p.table) |>
  tibble::rownames_to_column("term") |>
  dplyr::rename(estimate = .data$Estimate, standard_error = .data$`Std. Error`,
                z = .data$`z value`, p_value = .data$`Pr(>|z|)`) |>
  dplyr::mutate(incidence_rate_ratio = exp(.data$estimate))
readr::write_csv(factor_coef, file.path(out_dir, "tables", "Data_effort_factor_sensitivity.csv"))

# Continental-only fit checks whether the main slopes depend on the treatment of island categories. It is a sensitivity analysis, not a replacement model.
continental <- dplyr::filter(dat, .data$insularity == "Continental")
f_continental <- richness ~ log_area_z + te(temperature_z, log_precipitation_z, k = c(4, 4)) +
  log_ruggedness_z + local_specialist + collecting_continuity +
  s(x_sphere, y_sphere, z_sphere, bs = "tp", k = 25)
m_continental <- fit_nb_gam(f_continental, continental)
saveRDS(m_continental, file.path(out_dir, "models", "nb_continental_sensitivity.rds"))

continental_coef <- as.data.frame(summary(m_continental)$p.table) |>
  tibble::rownames_to_column("term") |>
  dplyr::rename(estimate = .data$Estimate, standard_error = .data$`Std. Error`,
                z = .data$`z value`, p_value = .data$`Pr(>|z|)`) |>
  dplyr::mutate(incidence_rate_ratio = exp(.data$estimate))
readr::write_csv(continental_coef, file.path(out_dir, "tables", "Supplementary_Table_S3_continental_sensitivity.csv"))

# Alternate spatial framework: an error-SAR sensitivity model on log1p richness. This is intentionally secondary because it changes the response distribution.
sar_formula <- log1p(richness) ~ log_area_z + temperature_z + I(temperature_z^2) +
  log_precipitation_z + I(log_precipitation_z^2) + log_ruggedness_z +
  insularity + local_specialist + collecting_continuity
sar_fit <- tryCatch(
  spatialreg::errorsarlm(sar_formula, data = dat, listw = lw6, zero.policy = TRUE, method = "eigen"),
  error = function(e) e
)
if (inherits(sar_fit, "error")) {
  sar_results <- tibble::tibble(term = "MODEL DID NOT CONVERGE", estimate = NA_real_,
                                standard_error = NA_real_, z = NA_real_, p_value = NA_real_)
} else {
  saveRDS(sar_fit, file.path(out_dir, "models", "sar_error_log1p_sensitivity.rds"))
  sar_results <- as.data.frame(summary(sar_fit)$Coef) |>
    tibble::rownames_to_column("term") |>
    dplyr::rename(estimate = .data$Estimate, standard_error = .data$`Std. Error`,
                  z = .data$`z value`, p_value = .data$`Pr(>|z|)`)
  sar_results <- dplyr::bind_rows(
    sar_results,
    tibble::tibble(term = "Spatial error lambda", estimate = sar_fit$lambda,
                   standard_error = sar_fit$lambda.se, z = sar_fit$lambda / sar_fit$lambda.se,
                   p_value = NA_real_)
  )
}
readr::write_csv(sar_results, file.path(out_dir, "tables", "Supplementary_Table_S4_SAR_sensitivity.csv"))

## ---- 5. Primary-model summaries ----
say("Creating effect and diagnostic tables")
primary_p <- as.data.frame(summary(m_spatial)$p.table) |>
  tibble::rownames_to_column("term") |>
  dplyr::rename(estimate_log = .data$Estimate, standard_error = .data$`Std. Error`,
                z = .data$`z value`, p_value = .data$`Pr(>|z|)`) |>
  dplyr::mutate(
    ci_low = .data$estimate_log - 1.96 * .data$standard_error,
    ci_high = .data$estimate_log + 1.96 * .data$standard_error,
    incidence_rate_ratio = exp(.data$estimate_log),
    irr_ci_low = exp(.data$ci_low), irr_ci_high = exp(.data$ci_high)
  )
primary_p_display <- primary_p |>
  dplyr::filter(.data$term != "(Intercept)") |>
  dplyr::mutate(term = dplyr::recode(
    .data$term,
    "log_area_z" = "Log area (1 SD)",
    "log_ruggedness_z" = "Log terrain ruggedness (1 SD)",
    "insularityLandBridge" = "Land-bridge island vs. continental",
    "insularityOceanic" = "Oceanic island vs. continental",
    "local_specialist" = "Local specialist activity (one level)",
    "collecting_continuity" = "Collecting continuity (one level)"
  ))
readr::write_csv(primary_p, file.path(out_dir, "tables", "Table_2_primary_model_coefficients_full.csv"))
readr::write_csv(primary_p_display, file.path(out_dir, "tables", "Table_2_primary_model_coefficients.csv"))

primary_s <- as.data.frame(summary(m_spatial)$s.table) |>
  tibble::rownames_to_column("term") |>
  dplyr::rename(edf = .data$edf, reference_df = .data$Ref.df, chi_square = .data$Chi.sq,
                p_value = .data$`p-value`)
readr::write_csv(primary_s, file.path(out_dir, "tables", "Data_primary_model_smooth_terms.csv"))

model_fit <- tibble::tibble(
  n_countries = nrow(dat),
  negative_binomial_theta = m_spatial$family$getTheta(TRUE),
  adjusted_R2 = summary(m_spatial)$r.sq,
  deviance_explained = summary(m_spatial)$dev.expl,
  AIC = stats::AIC(m_spatial),
  spatial_field_edf = primary_s$edf[grepl("x_sphere", primary_s$term)],
  climate_surface_edf = primary_s$edf[grepl("temperature_z", primary_s$term)]
)
readr::write_csv(model_fit, file.path(out_dir, "tables", "Supplementary_Table_S2_primary_model_fit.csv"))

data_summary <- tibble::tibble(
  statistic = c("Country-level units", "Recorded richness: range", "Recorded richness: median",
                "Recorded richness: mean", "Area (km2): range", "Annual mean temperature (C): range",
                "Annual precipitation (mm): range", "Terrain ruggedness (m TRI): range",
                "Continental units", "Land-bridge island units", "Oceanic island units"),
  value = c(
    as.character(nrow(dat)),
    paste0(min(dat$richness), "–", max(dat$richness)),
    sprintf("%.1f", median(dat$richness)), sprintf("%.1f", mean(dat$richness)),
    paste0(format(round(min(dat$area_km2)), big.mark = ","), "–", format(round(max(dat$area_km2)), big.mark = ",")),
    paste0(sprintf("%.1f", min(dat$temperature_c)), "–", sprintf("%.1f", max(dat$temperature_c))),
    paste0(round(min(dat$precipitation_mm)), "–", round(max(dat$precipitation_mm))),
    paste0(sprintf("%.1f", min(dat$ruggedness_m)), "–", sprintf("%.1f", max(dat$ruggedness_m))),
    as.character(sum(dat$insularity == "Continental")),
    as.character(sum(dat$insularity == "LandBridge")),
    as.character(sum(dat$insularity == "Oceanic"))
  )
)
readr::write_csv(data_summary, file.path(out_dir, "tables", "Data_analytical_summary.csv"))

# Country-level fitted values from the three nested models (reproducibility data file; observed/fitted ratios are descriptive, not estimates of shortfall).
country_fitted <- dat |>
  dplyr::transmute(
    iso = .data$iso, country = .data$country, observed = .data$richness,
    local_specialist = .data$local_specialist,
    collecting_continuity = .data$collecting_continuity,
    fitted_environment = as.numeric(stats::predict(m_environment, type = "response")),
    fitted_environment_effort = as.numeric(stats::predict(m_effort, type = "response")),
    fitted_spatial = as.numeric(stats::predict(m_spatial, type = "response"))
  ) |>
  dplyr::mutate(
    ratio_environment = .data$observed / .data$fitted_environment,
    ratio_environment_effort = .data$observed / .data$fitted_environment_effort,
    ratio_spatial = .data$observed / .data$fitted_spatial
  )
readr::write_csv(country_fitted, file.path(out_dir, "tables", "Data_S2_country_fitted_values.csv"))

## ---- 6. Publication figures ----
say("Generating high-resolution figures")
world_map <- ggplot2::map_data("world")
p_map <- ggplot2::ggplot() +
  ggplot2::geom_polygon(data = world_map,
                        ggplot2::aes(x = .data$long, y = .data$lat, group = .data$group),
                        fill = "grey94", colour = "grey80", linewidth = 0.12) +
  ggplot2::geom_point(data = dat,
                      ggplot2::aes(x = .data$longitude, y = .data$latitude, colour = .data$richness),
                      alpha = 0.9, size = 2.5) +
  ggplot2::scale_colour_viridis_c(option = "C", trans = "sqrt", name = "Recorded\nterminal taxa") +
  ggplot2::coord_quickmap(xlim = c(-180, 180), ylim = c(-58, 84), expand = FALSE) +
  ggplot2::labs(x = NULL, y = NULL) +
  theme_article(10) + ggplot2::theme(axis.text = ggplot2::element_blank(),
                                      axis.ticks = ggplot2::element_blank(),
                                      panel.grid = ggplot2::element_blank())
save_jpg(p_map, "Fig1_global_recorded_richness.jpg", 10.4, 5.4)

cv_order <- cv_summary$model[order(cv_summary$RMSE_log, decreasing = TRUE)]
cv_fold_range <- cv_fold |>
  dplyr::group_by(.data$model) |>
  dplyr::summarise(lo = min(.data$RMSE_log), hi = max(.data$RMSE_log), .groups = "drop")
cv_plot_df <- dplyr::left_join(cv_summary, cv_fold_range, by = "model")
p_cv <- ggplot2::ggplot(cv_plot_df,
                         ggplot2::aes(x = .data$RMSE_log,
                                      y = factor(.data$model, levels = cv_order))) +
  ggplot2::geom_errorbar(ggplot2::aes(xmin = .data$lo, xmax = .data$hi),
                         width = 0.16, colour = "grey45", linewidth = 0.55) +
  ggplot2::geom_point(size = 3.2, colour = "#1976A3") +
  ggplot2::labs(x = "Root mean squared error of log predicted richness", y = NULL) +
  theme_article(11) + ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
save_jpg(p_cv, "Fig2_spatially_blocked_model_comparison.jpg", 9.5, 4.8)

# Marginal effects explicitly set the residual spatial field to zero. This makes the panels communicate environment/effort effects rather than the location-specific latent term.
reference_data <- function(n = 1) {
  x <- dat |>
    dplyr::summarise(
      log_area_z = 0, log_ruggedness_z = 0, temperature_z = 0,
      log_precipitation_z = 0, insularity = "Continental", effort_index = 2,
      local_specialist = 0, collecting_continuity = 1,
      x_sphere = median(.data$x_sphere), y_sphere = median(.data$y_sphere),
      z_sphere = median(.data$z_sphere)
    )
  x$insularity <- factor(x$insularity, levels = levels(dat$insularity))
  x$effort_factor <- factor(x$effort_index, levels = 0:4)
  x[rep(1, n), , drop = FALSE]
}
predict_ci <- function(newdata) {
  p <- stats::predict(m_spatial, newdata = newdata, type = "link", se.fit = TRUE,
                      exclude = "s(x_sphere,y_sphere,z_sphere)")
  tibble::tibble(fit = exp(p$fit), lower = exp(p$fit - 1.96 * p$se.fit),
                 upper = exp(p$fit + 1.96 * p$se.fit))
}

area_grid <- reference_data(100)
area_grid$log_area_z <- seq(min(dat$log_area_z), max(dat$log_area_z), length.out = nrow(area_grid))
area_df <- dplyr::bind_cols(area_grid, predict_ci(area_grid))
p_area <- ggplot2::ggplot() +
  ggplot2::geom_point(data = dat, ggplot2::aes(x = .data$log_area_z, y = .data$richness),
                      colour = "grey30", alpha = 0.48, size = 1.75) +
  ggplot2::geom_ribbon(data = area_df, ggplot2::aes(x = .data$log_area_z, ymin = .data$lower, ymax = .data$upper),
                       fill = "#1976A3", alpha = 0.18) +
  ggplot2::geom_line(data = area_df, ggplot2::aes(x = .data$log_area_z, y = .data$fit),
                     colour = "#1976A3", linewidth = 0.9) +
  ggplot2::scale_y_continuous(trans = "log1p", labels = scales::label_number()) +
  ggplot2::labs(x = "Log area (standardized)",
                y = "Recorded richness (log1p scale)") +
  theme_article(9.5)
 
rug_grid <- reference_data(100)
rug_grid$log_ruggedness_z <- seq(min(dat$log_ruggedness_z), max(dat$log_ruggedness_z), length.out = nrow(rug_grid))
rug_df <- dplyr::bind_cols(rug_grid, predict_ci(rug_grid))
p_rug <- ggplot2::ggplot() +
  ggplot2::geom_point(data = dat, ggplot2::aes(x = .data$log_ruggedness_z, y = .data$richness),
                      colour = "grey30", alpha = 0.48, size = 1.75) +
  ggplot2::geom_ribbon(data = rug_df, ggplot2::aes(x = .data$log_ruggedness_z, ymin = .data$lower, ymax = .data$upper),
                       fill = "#1976A3", alpha = 0.18) +
  ggplot2::geom_line(data = rug_df, ggplot2::aes(x = .data$log_ruggedness_z, y = .data$fit),
                     colour = "#1976A3", linewidth = 0.9) +
  ggplot2::scale_y_continuous(trans = "log1p", labels = scales::label_number()) +
  ggplot2::labs(x = "Log ruggedness (standardized)",
                y = "Recorded richness (log1p scale)") +
  theme_article(9.5)

climate_axes <- tidyr::expand_grid(
  temperature_z = seq(min(dat$temperature_z), max(dat$temperature_z), length.out = 70),
  log_precipitation_z = seq(min(dat$log_precipitation_z), max(dat$log_precipitation_z), length.out = 70)
)
climate_grid <- reference_data(nrow(climate_axes))
climate_grid$temperature_z <- climate_axes$temperature_z
climate_grid$log_precipitation_z <- climate_axes$log_precipitation_z
climate_grid$predicted <- predict_ci(climate_grid)$fit
p_climate <- ggplot2::ggplot(climate_grid,
                             ggplot2::aes(x = .data$temperature_z, y = .data$log_precipitation_z,
                                          fill = .data$predicted)) +
  ggplot2::geom_raster(interpolate = TRUE) +
  ggplot2::geom_contour(ggplot2::aes(z = .data$predicted), colour = "white", linewidth = 0.25, alpha = 0.7) +
  ggplot2::geom_point(data = dat,
                      ggplot2::aes(x = .data$temperature_z, y = .data$log_precipitation_z),
                      inherit.aes = FALSE, alpha = 0.35, size = 0.7, colour = "grey15") +
  ggplot2::scale_fill_viridis_c(option = "C", trans = "sqrt", name = "Predicted\nrichness") +
  ggplot2::labs(x = "Annual mean temperature (standardized)",
                y = "Log annual precipitation (standardized)") + theme_article(9.5)

# Effort panel: each component is varied over its three levels with the other held at a level with which it co-occurs in the data (local specialist activity above 0 occurs only where collecting continuity is at least 1).
eff_cont <- reference_data(3)
eff_cont$collecting_continuity <- 0:2
eff_cont$local_specialist <- 0
eff_loc <- reference_data(3)
eff_loc$local_specialist <- 0:2
eff_loc$collecting_continuity <- 2
eff_df <- dplyr::bind_rows(
  dplyr::bind_cols(tibble::tibble(component = "Collecting continuity\n(no local specialist)", level = 0:2),
                   predict_ci(eff_cont)),
  dplyr::bind_cols(tibble::tibble(component = "Local specialist\n(continuous collecting)", level = 0:2),
                   predict_ci(eff_loc))
)
p_effort <- ggplot2::ggplot(eff_df, ggplot2::aes(x = factor(.data$level), y = .data$fit,
                                                 colour = .data$component, shape = .data$component)) +
  ggplot2::geom_linerange(ggplot2::aes(ymin = .data$lower, ymax = .data$upper),
                          linewidth = 0.85, position = ggplot2::position_dodge(width = 0.45)) +
  ggplot2::geom_point(size = 3, position = ggplot2::position_dodge(width = 0.45)) +
  ggplot2::scale_colour_manual(values = c("#1976A3", "#C2571A"), name = NULL) +
  ggplot2::scale_shape_manual(values = c(16, 17), name = NULL) +
  ggplot2::labs(x = "Rubric level of the component",
                y = "Predicted recorded richness") + theme_article(9.5) +
  ggplot2::theme(legend.position = "bottom")

p_effects <- (p_area + p_rug) / (p_climate + p_effort) +
patchwork::plot_annotation(
  tag_levels = "a",
  tag_prefix = "(",
  tag_suffix = ")"
)
save_jpg(p_effects, "Fig3_predictor_effects.jpg", 10.6, 8.2)

fitted <- as.numeric(stats::predict(m_spatial, type = "response"))
resid_df <- dat |>
  dplyr::mutate(pearson_residual = residuals(m_spatial, type = "pearson"), fitted = fitted)
p_resid_map <- ggplot2::ggplot() +
  ggplot2::geom_polygon(data = world_map,
                        ggplot2::aes(x = .data$long, y = .data$lat, group = .data$group),
                        fill = "grey94", colour = "grey80", linewidth = 0.12) +
  ggplot2::geom_point(data = resid_df,
                      ggplot2::aes(x = .data$longitude, y = .data$latitude, colour = .data$pearson_residual),
                      size = 2.4, alpha = 0.9) +
  ggplot2::scale_colour_gradient2(low = "#386CB0", mid = "white", high = "#D73027", midpoint = 0,
                                  name = "Pearson\nresidual") +
  ggplot2::coord_quickmap(xlim = c(-180, 180), ylim = c(-58, 84), expand = FALSE) +
  ggplot2::labs(title = "Residual geographic pattern after the spatial count model",
                subtitle = "Residual autocorrelation is quantified in Table S5", x = NULL, y = NULL) +
  theme_article(10) + ggplot2::theme(axis.text = ggplot2::element_blank(),
                                      axis.ticks = ggplot2::element_blank(), panel.grid = ggplot2::element_blank())
save_jpg(p_resid_map, "FigS1_residual_spatial_pattern.jpg", 10.4, 5.4)
 
p_fit <- ggplot2::ggplot(resid_df, ggplot2::aes(x = .data$fitted, y = .data$richness,
                                                colour = .data$effort_factor)) +
  ggplot2::geom_abline(intercept = 0, slope = 1, linewidth = 0.6, colour = "grey45", linetype = 2) +
  ggplot2::geom_point(size = 2, alpha = 0.78) +
  ggplot2::scale_x_continuous(trans = "log1p") + ggplot2::scale_y_continuous(trans = "log1p") +
  ggplot2::scale_colour_viridis_d(option = "D", end = 0.88, name = "Effort") +
  ggplot2::labs(title = "Observed versus fitted recorded richness", x = "Fitted richness (log1p scale)",
                y = "Observed richness (log1p scale)") + theme_article(10)
save_jpg(p_fit, "FigS2_observed_vs_fitted.jpg", 7.5, 6.2)
 
## ---- 7. Provenance ----
writeLines(capture.output(sessionInfo()), file.path(out_dir, "data", "sessionInfo.txt"))
writeLines(c(
  "Input data: Supplementary Material S1.csv.",
  "Response: recorded terminal-taxon richness from Faucherium, 4 November 2026.",
  "Environmental covariates and country coordinates: archived in Supplementary Material S1.",
  "Research effort: local_specialist and collecting_continuity (0–2 each) entered separately; effort_index is their sum.",
  "Residual spatial field: penalised spherical thin-plate smooth of unit-sphere coordinates."
), file.path(out_dir, "data", "analysis_provenance.txt"))
 
say("Analysis complete. Outputs written to %s", normalizePath(out_dir))