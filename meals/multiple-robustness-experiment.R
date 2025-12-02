##########################
# Multiple robustness experiment #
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
library(ranger)
library(dplyr)
library(ggplot2)
library(progressr)
library(future)
library(jsonlite)

# Setup parallelization
if (in_slurm) {
  n_workers <- as.integer(Sys.getenv("SLURM_CPUS_PER_TASK", unset = NA))
  plan(multicore, workers = n_workers)
} else {
  plan(multisession, workers = availableCores() - 1)
}

# Read estimators_config.json object
estimators_config <- read_json(
  "configs/estimators_config.json",
  simplifyVector = TRUE
)

# Read true_value
true_value <- readRDS("configs/mult_robst_true_value.rds")

# Read colors
estimator_colors <- readRDS("configs/estimator_colors.rds")

# Source required scripts
source("R/helpers/SL-wrappers.R")
source("R/dgp-functions/multiple-robustness-dgp.R")
source("R/method-functions/make-cmldiffvar-method.R")
source("R/eval-functions/evaluate-absolute-bias.R")
source("R/viz-functions/viz-multiple-robustness-scenario.R")

##########################
# OS Methods #
##########################
os_all_misspecified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$os_ps_misspecified_ce_misspecified
  ),
  .name = "os-estimator_all-misspecified"
)
os_ps_misspecified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$os_ps_misspecified_ce_well_specified
  ),
  .name = "os-estimator_ps-misspecified"
)
os_cond_exp_outcome_misspecified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$os_ps_well_specified_ce_misspecified
  ),
  .name = "os-estimator_cond-exp-outcome-misspecified"
)
os_all_well_specified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$os_ps_well_specified_ce_well_specified
  ),
  .name = "os-estimator_all-well-specified"
)

##########################
# TMLE Methods #
##########################
tmle_all_misspecified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$tmle_ps_misspecified_ce_misspecified
  ),
  .name = "tmle-estimator_all-misspecified"
)
tmle_ps_misspecified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$tmle_ps_misspecified_ce_well_specified
  ),
  .name = "tmle-estimator_ps-misspecified"
)
tmle_cond_exp_outcome_misspecified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$tmle_ps_well_specified_ce_misspecified
  ),
  .name = "tmle-estimator_cond-exp-outcome-misspecified"
)
tmle_all_well_specified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$tmle_ps_well_specified_ce_well_specified
  ),
  .name = "tmle-estimator_all-well-specified"
)

##########################
# CFOS Methods #
##########################
cfos_all_misspecified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$cfos_ps_misspecified_ce_misspecified
  ),
  .name = "cfos-estimator_all-misspecified"
)
cfos_ps_misspecified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$cfos_ps_misspecified_ce_well_specified
  ),
  .name = "cfos-estimator_ps-misspecified"
)
cfos_cond_exp_outcome_misspecified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$cfos_ps_well_specified_ce_misspecified
  ),
  .name = "cfos-estimator_cond-exp-outcome-misspecified"
)
cfos_all_well_specified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$cfos_ps_well_specified_ce_well_specified
  ),
  .name = "cfos-estimator_all-well-specified"
)

##########################
# CFTMLE Methods #
##########################
cftmle_all_misspecified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$cftmle_ps_misspecified_ce_misspecified
  ),
  .name = "cftmle-estimator_all-misspecified"
)
cftmle_ps_misspecified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$cftmle_ps_misspecified_ce_well_specified
  ),
  .name = "cftmle-estimator_ps-misspecified"
)
cftmle_cond_exp_outcome_misspecified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$cftmle_ps_well_specified_ce_misspecified
  ),
  .name = "cftmle-estimator_cond-exp-outcome-misspecified"
)
cftmle_all_well_specified_method <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$cftmle_ps_well_specified_ce_well_specified
  ),
  .name = "cftmle-estimator_all-well-specified"
)

##########################
# Data Generating Process #
##########################
dgp <- create_dgp(
  .dgp_fun = multiple_robustness_dgp_fun,
  .name = "mult_robst_dgp"
)

##########################
# Evaluator #
##########################
eval <- create_evaluator(
  .eval_fun = evaluate_absolute_bias_fun,
  .name = "absolute_bias",
  true_value = true_value
)

##########################
# Visualizer #
##########################
viz <- create_visualizer(
  .viz_fun = viz_multiple_robustness_scenario_fun,
  .name = "mult_robst_viz",
  estimator_colors = estimator_colors
)

##########################
# Setting up experiment #
##########################
experiment <- create_experiment(name = "mult_robust_sim") |>
  add_dgp(dgp) |>
  add_method(os_all_misspecified_method) |>
  add_method(os_ps_misspecified_method) |>
  add_method(os_cond_exp_outcome_misspecified_method) |>
  add_method(os_all_well_specified_method) |>
  add_method(tmle_all_misspecified_method) |>
  add_method(tmle_ps_misspecified_method) |>
  add_method(tmle_cond_exp_outcome_misspecified_method) |>
  add_method(tmle_all_well_specified_method) |>
  add_method(cfos_all_misspecified_method) |>
  add_method(cfos_ps_misspecified_method) |>
  add_method(cfos_cond_exp_outcome_misspecified_method) |>
  add_method(cfos_all_well_specified_method) |>
  add_method(cftmle_all_misspecified_method) |>
  add_method(cftmle_ps_misspecified_method) |>
  add_method(cftmle_cond_exp_outcome_misspecified_method) |>
  add_method(cftmle_all_well_specified_method) |>
  add_evaluator(eval) |>
  add_visualizer(viz) |>
  add_vary_across(
    .dgp = "mult_robst_dgp",
    n=c(125, 250, 500, 1000, 2000)
  )

##########################
# Running experiment #
##########################
set.seed(7234)
handlers("progress")
n_reps <- 500
results <- progressr::with_progress(
  run_experiment(
    experiment = experiment,
    n_reps = n_reps,
    future.packages = c(
      "SuperLearner", "cmldiffvar", "ggplot2", "dplyr", "ranger"
    ),
    future.globals = names(as.list(.GlobalEnv)),
    future.seed = TRUE
  )
)

##########################
# Saving results #
##########################
# Save rds object of the results
saveRDS(results, "outputs/rds/multiple-robustness-experiment-results.rds")

# Add n_reps to plot
p <- results$viz_results$mult_robst_viz

# Save plots in pdf for easy accessibility
ggsave(
  "outputs/plots/multiple-robustness-experiment-plot.jpeg",
  plot = p,
  width = 10,
  height = 5
)

