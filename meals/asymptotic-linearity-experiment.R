##########################
# Asymptotic linearity experiment #
##########################

# Check if in code is running in SLURM
in_slurm <- !is.na(Sys.getenv("SLURM_JOB_ID", unset = NA))

if(in_slurm) {
  message("Running in SLURM")
  # Set personal library
  .libPaths(c("~/R/library", .libPaths()))
  .libPaths(c("~/scratch/cmldiffvar", .libPaths()))
}

# Load required libraries
library(simChef)
library(cmldiffvar)
library(SuperLearner)
library(earth)
library(ranger)
library(dplyr)
library(ggplot2)
library(progressr)
library(patchwork)
library(future)
library(jsonlite)

# Setup parallelization
if (in_slurm) {
  n_workers <- as.integer(Sys.getenv("SLURM_CPUS_PER_TASK", unset = NA))
  plan(multicore, workers = n_workers)
} else {
  plan(multisession, workers = availableCores() - 2)
}

# Read estimators_config.json object
estimators_config <- read_json(
  "configs/estimators_config.json",
  simplifyVector = TRUE
)

# Read true_value
true_value <- readRDS("configs/asympt_lin_true_value.rds")

# Read colors
estimator_colors <- readRDS("configs/estimator_colors.rds")

# Source required scripts
source("R/helpers/SL-wrappers.R")
source("R/dgp-functions/asymptotic-linearity-dgp.R")
source("R/method-functions/make-cmldiffvar-method.R")
source("R/eval-functions/evaluate-absolute-bias.R")
source("R/eval-functions/evaluate-coverage.R")
source("R/eval-functions/evaluate-variance.R")
source("R/viz-functions/viz-asymptotic-linearity-scenario.R")

##########################
# Methods #
##########################
os_estimator_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$os_ps_default_ce_default
  ),
  .name = "os-estimator"
)
cfos_estimator_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$cfos_ps_default_ce_default
  ),
  .name = "cfos-estimator"
)
tmle_estimator_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$tmle_ps_default_ce_default
  ),
  .name = "tmle-estimator"
)
cftmle_estimator_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$cftmle_ps_default_ce_default
  ),
  .name = "cftmle-estimator"
)

##########################
# Data Generating Process #
##########################
dgp <- create_dgp(
  .dgp_fun = asymptotic_linearity_dgp_fun,
  .name = "asympt_lin_dgp"
)

##########################
# Evaluator #
##########################
abs_bias_eval <- create_evaluator(
  .eval_fun = evaluate_absolute_bias_fun,
  .name = "abs_bias_eval",
  true_value = true_value
)

coverage_eval <- create_evaluator(
  .eval_fun = evaluate_coverage_fun,
  .name = "coverage_eval",
  true_value = true_value
)

variance_eval <- create_evaluator(
  .eval_fun = evaluate_variance_fun,
  .name = "variance_eval"
)

##########################
# Visualizer #
##########################
viz <- create_visualizer(
  .viz_fun = viz_asymptotic_linearity_scenario_fun,
  .name = "asympt_lin_viz",
  estimator_colors = estimator_colors
)

##########################
# Setting up experiment #
##########################
experiment <- create_experiment(name = "asympt_lin_sim") |>
  add_dgp(dgp) |>
  add_method(os_estimator_method) |>
  add_method(cfos_estimator_method) |>
  add_method(tmle_estimator_method) |>
  add_method(cftmle_estimator_method) |>
  add_evaluator(abs_bias_eval) |>
  add_evaluator(coverage_eval) |>
  add_evaluator(variance_eval) |>
  add_visualizer(viz) |>
  add_vary_across(
    .dgp = "asympt_lin_dgp",
    n=c(125, 200, 500, 1000, 2000)
  )

##########################
# Running experiment #
##########################
set.seed(379012)
handlers("progress")
n_reps <- 500
results <- progressr::with_progress(
  run_experiment(
    experiment = experiment,
    n_reps = n_reps,
    future.packages = c(
      "SuperLearner", "cmldiffvar", "ggplot2", "dplyr", "xgboost", "ranger",
      "earth", "patchwork"
    ),
    future.globals = names(as.list(.GlobalEnv)),
    future.seed = TRUE
  )
)

##########################
# Saving results #
##########################
# Save rds object of the results
saveRDS(results, "outputs/rds/asymptotic-linearity-experiment-results.rds")

# Add n_reps to plot
p <- results$viz_results$asympt_lin_viz

# Save plots in pdf for easy accessibility
ggsave(
  "outputs/plots/asymptotic-linearity-experiment-plot.jpeg",
  plot = p,
  width = 10,
  height = 5
)
