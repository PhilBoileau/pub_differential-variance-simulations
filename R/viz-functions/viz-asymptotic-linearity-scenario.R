##########################
# Visualizer for the asymptotic linearity scenario #
##########################

# Produces plots for absolute bias, coverage, and variance, colored by
# estimator type
viz_asymptotic_linearity_scenario_fun <- function(
    eval_results,
    estimator_colors
) {
  # Join all evaluation results
  merged_results <- dplyr::left_join(
    eval_results$abs_bias_eval,
    eval_results$coverage_eval,
    by = c("n", "method_name")) |>
    dplyr::left_join(
      eval_results$variance_eval,
      by = c("n", "method_name")
    ) |>
    mutate(
      method_name = factor(
        method_name,
        levels = c(
          "os-estimator", "tmle-estimator", "cfos-estimator", "cftmle-estimator"
        )
      ),
      scaled_absolute_bias = sqrt(n) * absolute_bias,

      flag_abs_bias_outlier = factor(
        ifelse(absolute_bias > 1.5, "Yes", "No"),
        levels = c("Yes", "No")),
      flag_variance_outlier = factor(
        ifelse(variance > 1, "Yes", "No"),
        levels = c("Yes", "No")),
      flag_scaled_abs_bias_outlier = factor(
        ifelse(scaled_absolute_bias > 4.5, "Yes", "No"),
        levels = c("Yes", "No")),
      # absolute_bias = ifelse(
      #   absolute_bias > 1.5, 1.5, absolute_bias),
      variance = ifelse(
        variance > 0.1, 0.1, variance),
      # scaled_absolute_bias = ifelse(
      #   scaled_absolute_bias > 4.5, 4.5, scaled_absolute_bias)
    )

  # Reshape evaluation results from wide to long format
  merged_results_long <- merged_results |>
    tidyr::pivot_longer(
      cols = c(absolute_bias, scaled_absolute_bias, coverage, variance),
      names_to = "metric",
      values_to = "value"
    )

  # Plot absolute bias
  plt_abs_bias <- ggplot2::ggplot(
    merged_results_long[merged_results_long$metric == "absolute_bias", ],
    aes(x = n, y = value, color = method_name)
  ) +
    ggplot2::geom_line(alpha = 0.7) +
    ggplot2::geom_point(
      alpha = 0.7,
      aes(shape = flag_abs_bias_outlier)
    ) +
    ggplot2::geom_hline(yintercept = 0, linetype = 2) +
    ggplot2::theme_bw() +
    ggplot2::labs(y="Absolute empirical bias", x = "Sample size (n)") +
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
    )

  # Plot scaled absolute bias
  plt_scaled_abs_bias <- ggplot2::ggplot(
    merged_results_long[merged_results_long$metric == "scaled_absolute_bias", ],
    aes(x = n, y = value, color = method_name)
  ) +
    ggplot2::geom_line(alpha = 0.7) +
    ggplot2::geom_point(
      alpha = 0.7,
      aes(shape = flag_scaled_abs_bias_outlier)
    ) +
    ggplot2::geom_hline(yintercept = 0, linetype = 2) +
    ggplot2::theme_bw() +
    ggplot2::labs(y="Scaled absolute empirical bias", x = "Sample size (n)") +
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
    )

  # Plot coverage
  plt_coverage <- ggplot2::ggplot(
    merged_results_long[merged_results_long$metric == "coverage", ],
    aes(x = n, y = value, color = method_name)
  ) +
    ggplot2::geom_line(alpha = 0.7) +
    ggplot2::geom_point(alpha = 0.7) +
    ggplot2::geom_hline(yintercept = 0.95, linetype = 2) +
    ggplot2::theme_bw() +
    ggplot2::labs(
      y="Empirical coverage", x = "Sample size (n)"
    ) +
    ggplot2::scale_y_continuous(labels = scales::percent) +
    ggplot2::scale_color_manual(
      name = "Estimator",
      values = estimator_colors,
      labels = c(
        "cfos-estimator" = "CFOS", "cftmle-estimator" = "CFTMLE",
        "os-estimator" = "OS", "tmle-estimator" = "TMLE"
      )
    )

  # Plot variance
  plt_variance <- ggplot2::ggplot(
    merged_results_long[merged_results_long$metric == "variance", ],
    aes(x = n, y = value, color = method_name)
  ) +
    ggplot2::geom_line(alpha = 0.7) +
    ggplot2::geom_point(
      alpha = 0.7,
      aes(shape = flag_variance_outlier)
    ) +
    ggplot2::geom_hline(yintercept = 0, linetype = 2) +
    ggplot2::labs(
      x="Sample size (n)", y="Empirical variance", color = "Method"
    ) +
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
    )

  # Combine plots vertically with shared legend
  plt <- patchwork::wrap_plots(
    plt_abs_bias, plt_variance, plt_scaled_abs_bias, plt_coverage,
    ncol = 2,
    guides = "collect"
  )

  return(plt)
}
