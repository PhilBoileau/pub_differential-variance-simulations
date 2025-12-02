##########################
# Proportion of significant p_value evaluator #
##########################
evaluate_prop_signif_p_fun<- function(fit_results) {
  # Compute proportion of significant p_value across repetitions
  out <- fit_results |>
    dplyr::rename(method_name = .method_name) |>
    dplyr::group_by(n, method_name, error_rate) |>
    dplyr::summarise(
      prop = mean(as.numeric(p_value <=0.05))
    )

  return(out)
}
