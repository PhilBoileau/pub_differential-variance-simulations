##########################
# Constant ITE violations experiment #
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
  plan(multisession, workers = availableCores() - 1)
}

# Read estimators_config.json object
estimators_config <- read_json(
  "configs/estimators_config.json",
  simplifyVector = TRUE
)

# Read colors
estimator_colors <- readRDS("configs/estimator_colors.rds")

# Source required scripts
source("R/helpers/SL-wrappers.R")
source("R/dgp-functions/constant-ITE-violations-dgp.R")
source("R/method-functions/make-cmldiffvar-method.R")
source("R/method-functions/causal-random-forest-with-error.R")
source("R/method-functions/causal-random-forest-without-error.R")
source("R/eval-functions/evaluate-prop-signif-p.R")
source("R/viz-functions/viz-constant-ITE-violations-scenario.R")

##########################
# Methods without measurement error #
##########################
os_estimator <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$os_ps_default_ce_default_with_em
  ),
  .name = "os-estimator"
)
cfos_estimator  <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$cfos_ps_default_ce_default_with_em
  ),
  .name = "cfos-estimator"
)
tmle_estimator  <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$tmle_ps_default_ce_default_with_em
  ),
  .name = "tmle-estimator"
)
cftmle_estimator  <- create_method(
  .method_fun = make_cmldiffvar_method(
    estimators_config$cftmle_ps_default_ce_default_with_em
  ),
  .name = "cftmle-estimator"
)

c.forest_estimator  <- create_method(
  .method_fun = causal_random_forest_estimator_without_error,
  .name = "c.forest-estimator"
)

##########################
# Data Generating Process #
##########################
dgp <- create_dgp(
  .dgp_fun = constant_ITE_violations_dgp_fun,
  .name = "constant_ITE_violations_dgp",
)

##########################
# Evaluator #
##########################
eval <- create_evaluator(
  .eval_fun = evaluate_prop_signif_p_fun,
  .name = "prop_signif_p_eval"
)

##########################
# Visualizer #
##########################
viz <- create_visualizer(
  .viz_fun = viz_constant_ITE_violations_scenario_fun,
  .name = "constant_ITE_violations_viz",
  estimator_colors = estimator_colors
)

##########################
# Setting up experiment #
##########################
experiment <- create_experiment(name = "constant_ITE_violations") |>
  add_dgp(dgp) |>
  add_method(os_estimator) |>
  add_method(cfos_estimator) |>
  add_method(tmle_estimator) |>
  add_method(cftmle_estimator) |>
  add_method(c.forest_estimator) |>
  add_evaluator(eval) |>
  add_visualizer(viz) |>
  add_vary_across(
    .dgp = "constant_ITE_violations_dgp",
    n=c(125, 200, 500, 1000, 2000)
  ) |>
  add_vary_across(
    .dgp = "constant_ITE_violations_dgp",
    error_rate=c(0, 1/3, 2/3, 1)
  )

##########################
# Running experiment #
##########################
set.seed(926234)
handlers("progress")
n_reps <- 500
results <- progressr::with_progress(
  run_experiment(
    experiment = experiment,
    n_reps = n_reps,
    future.packages = c(
      "SuperLearner", "cmldiffvar", "ggplot2", "dplyr", "grf"
    ),
    future.globals = names(as.list(.GlobalEnv)),
    future.seed = TRUE
  )
)

##########################
# Saving results #
##########################
# Save rds object of the results
saveRDS(results, "outputs/rds/constant_ITE_violations-experiment-results.rds")

# Add n_reps to plot
p <- results$viz_results$constant_ITE_violations_viz

# Save plots in pdf for easy accessibility
ggsave(
  "outputs/plots/constant_ITE_violations-experiment-plot.jpeg",
  plot = p,
  width = 10,
  height = 5
)
