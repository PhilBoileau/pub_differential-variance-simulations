##########################
# Coverage evaluator #
##########################
evaluate_coverage_fun <- function(fit_results, true_value) {
  # Check if true_value was passed
  if(is.null(true_value)) {
    stop("You forgot to specify true_value")
  }

  # Compute coverage across repetitions
  out <- fit_results |>
    dplyr::rename(method_name = .method_name) |>
    dplyr::group_by(n, method_name) |>
    dplyr::summarise(
      coverage = mean(as.numeric(true_value >= ci_low & true_value <= ci_high))
    )

  return(out)
}
