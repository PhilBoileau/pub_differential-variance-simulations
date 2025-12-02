##########################
# Evaluator function generator #
##########################

# Creates an evaluator function based on metrics
# Metrics are: "abs_bias", "variance", "coverage", "prop_p"
# true_value is used for abs_bias and coverage calculations
make_evaluator <- function(metrics, true_value = NULL) {

  # Define metric calculation functions
  metric_functions <- list(
    abs_bias = function(estimate, true_value) abs(mean(estimate - true_value)),
    variance = function(se) mean(se^2),
    coverage = function(ci_low, ci_high, true_value) {
      mean(as.numeric(true_value >= ci_low & true_value <= ci_high))
    },
    prop_p = function(p_value) mean(as.numeric(p_value <= 0.05))
  )

  # Get metrics selected
  selected_metrics <- metric_functions[metrics]

  # Return a function that applies the selected metrics to fit results
  function(fit_results) {
    out <- fit_results |>
      dplyr::mutate(true_value = true_value) |>
      dplyr::rename(method_name = .method_name) |>
      dplyr::group_by(n, method_name)

    out |> dplyr::summarise(
      absolute_bias = if ("abs_bias" %in% metrics) metric_functions$abs_bias(estimate, true_value) else NA,
      variance = if ("variance" %in% metrics) metric_functions$variance(se) else NA,
      coverage = if ("coverage" %in% metrics) metric_functions$coverage(ci_low, ci_high, true_value) else NA,
      prop = if ("prop_p" %in% metrics) metric_functions$abs_bias(p_value) else NA
    )
  }
}
