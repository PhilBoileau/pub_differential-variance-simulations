##########################
# Causal random forest estimator with effect modifier #
##########################

# Fits a causal random forest and tests calibration for heterogeneity
causal_random_forest_estimator_with_error <- function(
    Y, A, W1, W2, V, ps
) {

  print(length(V))
  print(length(V_error))

  # Combine covariates into X
  X <- data.frame(
    W1 = W1,
    W2 = W2,
    V_error  = V_error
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
