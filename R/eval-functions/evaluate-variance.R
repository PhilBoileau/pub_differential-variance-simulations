##########################
# Variance evaluator #
##########################
evaluate_variance_fun <- function(fit_results) {
  # Compute variance across repetitions
  print(fit_results)
  out <- fit_results |>
    dplyr::rename(method_name = .method_name) |>
    dplyr::group_by(n, method_name) |>
    dplyr::summarise(
      variance = mean(se^2)
    )

  return(out)
}
