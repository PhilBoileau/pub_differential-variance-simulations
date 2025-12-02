##########################
# Visualizer for violations of the constant ITE assumption #
##########################

# Produces plots of empirical power across sample sizes, stratified by
# effect modifier flag, colored by estimator type
viz_constant_ITE_violations_scenario_fun <- function(
    eval_results,
    estimator_colors
) {
  eval_results <- eval_results$prop_signif_p_eval |>
    mutate(
      error_rate = paste0(
        "Measurement error rate: ", trimws(format(round(error_rate * 100, 1), nsmall = 1)),
        "%")
      ,
      error_rate = factor(
        error_rate,
        levels = paste("Measurement error rate:", c("0.0%", "33.3%", "66.7%", "100.0%"))
      ),
      method_name = factor(
        method_name,
        levels = c(
          "os-estimator", "tmle-estimator", "cfos-estimator",
          "cftmle-estimator", "c.forest-estimator"
        )
      )
    )

  # Plot empirical power against sample size
  plt <- ggplot2::ggplot(
    eval_results,
    aes(x = n, y = prop, color = method_name, linetype = method_name)
  ) +
    ggplot2::facet_wrap(~ vars(error_rate), ncol = 2) +
    ggplot2::geom_line(alpha = 0.7) +
    ggplot2::geom_point(alpha = 0.7) +
    ggplot2::geom_hline(yintercept = 1, linetype = 2) +
    ggplot2::theme_bw() +
    ggplot2::facet_wrap(~error_rate, nrow = 2) +
    ggplot2::scale_color_manual(
      name = "Estimator",
      values = estimator_colors,
      labels = c(
        "cfos-estimator" = "CFOS", "cftmle-estimator" = "CFTMLE",
        "os-estimator" = "OS", "tmle-estimator" = "TMLE",
        "c.forest-estimator" = "Causal Forest"
      )
    ) +
    ggplot2::scale_y_continuous(labels = scales::percent) +
    ggplot2::scale_linetype_manual(
      values = c(
        "cfos-estimator" = 1,
        "cftmle-estimator" = 1,
        "os-estimator" = 1,
        "tmle-estimator" = 1,
        "c.forest-estimator" = 1
      ),
      labels = c(
        "cfos-estimator" = "CFOS", "cftmle-estimator" = "CFTMLE",
        "os-estimator" = "OS", "tmle-estimator" = "TMLE",
        "c.forest-estimator" = "Causal Forest"
      )
    ) +
    ggplot2::labs(
      x = "Sample size (n)",
      y = "Empirical power",
      color = "Estimator",
      linetype = "Estimator"
    )

  return(plt)
}
