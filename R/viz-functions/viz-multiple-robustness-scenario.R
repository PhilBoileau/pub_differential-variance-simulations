##########################
# Visualizer for multiple robustness scenario #
##########################

# Produces plots of absolute bias across sample sizes,
# stratified by nuisance scenarios, colored by estimator type
viz_multiple_robustness_scenario_fun <- function(
    eval_results,
    estimator_colors
) {

  # Reshape evaluation results
  eval_results <- eval_results[[1]] |>
    tidyr::separate(
      col = method_name,
      into = c("estimator_type", "nuisance_scenarios"),
      sep = "_",
      extra = "merge"
    ) |>
    mutate(
      nuisance_scenarios = case_when(
        nuisance_scenarios == "all-misspecified" ~ "All misspecified",
        nuisance_scenarios == "all-well-specified" ~ "All well-specified",
        nuisance_scenarios == "cond-exp-outcome-misspecified" ~
          "Outcome regressions misspecified",
        nuisance_scenarios == "ps-misspecified" ~
          "Propensity score misspecified"
      ),
      estimator_type = factor(
        estimator_type,
        levels = c(
          "os-estimator", "tmle-estimator", "cfos-estimator", "cftmle-estimator"
        )
      ),
      flag_outlier = ifelse(
        absolute_bias > 1.3, "Yes", "No"
      ),
      absolute_bias = ifelse(
        absolute_bias > 1.3, 1.3, absolute_bias
      )
    )

  # Plot absolute bias by sample size, stratified by nuisance scenarios
  plt <- ggplot2::ggplot(
    eval_results,
    aes(x = n, y = absolute_bias, color = estimator_type)
  ) +
    ggplot2::geom_line(alpha = 0.7) +
    ggplot2::geom_point(
      alpha = 0.7,
      aes(shape = flag_outlier)
    ) +
    ggplot2::coord_cartesian(ylim = c(-0.05, 1.3)) +
    ggplot2::geom_hline(yintercept = 0, linetype = 2) +
    ggplot2::facet_wrap(~nuisance_scenarios, ncol = 2) +
    ggplot2::theme_bw() +
    ggplot2::scale_color_manual(
      name = "Estimator",
      values = estimator_colors,
      labels = c(
        "cfos-estimator" = "CFOS", "cftmle-estimator" = "CFTMLE",
        "os-estimator" = "OS", "tmle-estimator" = "TMLE"
      )
    ) +
    ggplot2::scale_shape_manual(
      values = c("No" = 16, "Yes" = 8),
      guide = "none"
    ) +
    ggplot2::labs(
      x = "Sample size (n)",
      y = "Absolute empirical bias",
      color = "Estimator"
    )

  return(plt)
}
