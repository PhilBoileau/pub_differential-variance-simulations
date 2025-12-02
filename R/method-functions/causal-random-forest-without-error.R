##########################
# Causal random forest estimator without effect modifier #
##########################

# Fits a causal random forest and tests calibration for heterogeneity
causal_random_forest_estimator_without_error <- function(Y, A, W1, W2, V, V_error, ps) {

  # Combine covariates into X
  X <- data.frame(
    W1 = W1,
    W2 = W2,
    V = V
  )

  # Fit causal forest
  c.forest <- grf::causal_forest(X, Y, A)

  # Test heterogeneity of treatment effect
  hte.test <- grf::test_calibration(c.forest)

  # Extract p-value
  p_value.tibble <- tibble(
    p_value = hte.test["differential.forest.prediction", "Pr(>t)"]
  )

  return(p_value.tibble)
}
