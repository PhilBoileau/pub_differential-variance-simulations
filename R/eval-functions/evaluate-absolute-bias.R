##########################
# Absolute bias evaluator #
##########################
evaluate_absolute_bias_fun <- function(fit_results, true_value = NULL) {
  # Check if true_value was passed
  if(is.null(true_value)) {
    stop("You forgot to specify true_value")
  }

  # Compute absolute bias across repetitions
  out <- fit_results |>
    dplyr::rename(method_name = .method_name) |>
    dplyr::group_by(n, method_name) |>
    dplyr::summarise(
      absolute_bias = abs(mean(estimate - true_value))
    )

  return(out)
}
