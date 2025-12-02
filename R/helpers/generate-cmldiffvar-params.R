####################################################
# Generate cmldiffvar parameter configs for each scenarios #
####################################################

# Base general SL libraries
SL_libraries <- list(
  propensity_score = c(
    "SL.glm", "SL.glm.interaction", "SL.earth", "SL.ranger"
  ),
  cond_exp_outcome = c(
    "SL.glm", "SL.glm.interaction", "SL.earth", "SL.ranger"
  ),
  cond_exp_sq_outcome = c(
    "SL.glm.interaction", "SL.ranger"
  )
)

# Estimator types
estimator_types <- c("cfos", "tmle", "cftmle", "os")

# Cross-fit settings per estimator
cross_fit_map <- list(
  cfos = TRUE,
  tmle = FALSE,
  cftmle = TRUE,
  os = FALSE
)

# Base adjustment variables
base_vars <- c("W1","W2")
base_vars_with_em <- c("W1","W2","V")

# Set up estimators_config list
estimators_config <- list()

##########################
# Generate estimators #
##########################
# Specific for multiple robustness scenario
for(est in estimator_types) {
  for(ps in c("well_specified","misspecified")) {
    for(ce in c("well_specified","misspecified")) {
      name <- paste0(est, "_ps_", ps, "_ce_", ce)

      propensity_score_library <- "SL.glm"

      cond_exp_outcome_library <-
        if(ce=="misspecified") "SL.mean" else "SL.ranger"

      cond_exp_sq_outcome_library <-
        if(ce=="misspecified") "SL.mean" else "SL.ranger"

      ps_adj_var_names <-
        if(ps=="misspecified") c("W2") else c("W1", "W2")

      if(grepl("tmle", est)) estimator_type <- "tmle"
      if(grepl("os", est)) estimator_type <- "one-step"

      estimators_config[[name]] <- list(
        estimand_type = "relative",
        estimator_type = estimator_type,
        confidence_level = 0.95,
        propensity_score_adj_var_names = ps_adj_var_names,
        cond_exp_outcome_adj_var_names = base_vars,
        treatment_var_name = "A",
        propensity_score_var_name = NA,
        outcome_var_name = "Y",
        propensity_score_library = propensity_score_library,
        cond_exp_outcome_library = cond_exp_outcome_library,
        cond_exp_sq_outcome_library = cond_exp_sq_outcome_library,
        num_nuisance_sl_folds = 5,
        cross_fit = cross_fit_map[[est]],
        num_cross_fit_folds = 5,
        parallel = FALSE
      )
    }
  }
}

# Without effect modifier
for(est in estimator_types) {
  name <- paste0(est, "_ps_default_ce_default")

  if(grepl("tmle", est)) estimator_type <- "tmle"
  if(grepl("os", est)) estimator_type <- "one-step"

  estimators_config[[name]] <- list(
    estimand_type = "absolute",
    estimator_type = estimator_type,
    confidence_level = 0.95,
    propensity_score_adj_var_names = base_vars,
    cond_exp_outcome_adj_var_names = base_vars,
    treatment_var_name = "A",
    propensity_score_var_name = NA,
    outcome_var_name = "Y",
    propensity_score_library = SL_libraries$propensity_score,
    cond_exp_outcome_library = SL_libraries$cond_exp_outcome,
    cond_exp_sq_outcome_library = SL_libraries$cond_exp_sq_outcome,
    num_nuisance_sl_folds = 5,
    cross_fit = cross_fit_map[[est]],
    num_cross_fit_folds = 5,
    parallel = FALSE
  )
}


# With effect modifiers
for(est in estimator_types) {
  name <- paste0(est, "_ps_default_ce_default_with_em")

  if(grepl("tmle", est)) estimator_type <- "tmle"
  if(grepl("os", est)) estimator_type <- "one-step"

  estimators_config[[name]] <- list(
    estimand_type = "absolute",
    estimator_type = estimator_type,
    confidence_level = 0.95,
    propensity_score_adj_var_names = base_vars_with_em,
    cond_exp_outcome_adj_var_names = base_vars_with_em,
    treatment_var_name = "A",
    propensity_score_var_name = "ps",
    outcome_var_name = "Y",
    cond_exp_outcome_library = "SL.glm",
    cond_exp_sq_outcome_library = "SL.glm",
    num_nuisance_sl_folds = 5,
    cross_fit = cross_fit_map[[est]],
    num_cross_fit_folds = 5,
    parallel = FALSE
  )
}


# Save estimators_config.rds object
jsonlite::write_json(
  estimators_config,
  "configs/estimators_config.json",
  pretty = TRUE,
  auto_unbox = TRUE
)
