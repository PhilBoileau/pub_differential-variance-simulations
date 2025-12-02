####################################################
# SL wrappers for well-/misspecified models (multiple robustness) #
####################################################

# SuperLearner wrapper for well-specified propensity score
SL.ps_well_specified <- function(Y, X, newX, ...) {
  formula_str <- "Y ~ W1 + W2"
  formula <- stats::as.formula(formula_str)
  data_train <- data.frame(Y = Y, X)

  fit_glm <- stats::glm(
    formula,
    data = data_train,
    family = stats::binomial(link = "logit"),
    maxit = 1000
  )

  pred <- stats::predict(fit_glm, newdata = newX, type = "response")

  fit <- list(object = fit_glm)
  class(fit) <- "SL.glm"
  out <- list(pred = pred, fit = fit)
  return(out)
}

# SuperLearner wrapper for misspecified propensity score
SL.ps_misspecified <- function(Y, X, newX, ...) {
  formula_str <- "Y ~ W2"
  formula <- stats::as.formula(formula_str)
  data_train <- data.frame(Y = Y, X)

  fit_glm <- stats::glm(
    formula,
    data = data_train,
    family = stats::binomial(link = "logit"),
    maxit = 1000
  )

  pred <- stats::predict(fit_glm, newdata = newX, type = "response")

  fit <- list(object = fit_glm)
  class(fit) <- "SL.glm"
  out <- list(pred = pred, fit = fit)
  return(out)
}

# SuperLearner wrapper for well-specified conditional expected outcome
SL.cond_exp_outcome_well_specified <- function(Y, X, newX, ...) {
  formula_str <- "Y ~ A + W1 + W2 + I(A*W2) + I(W1*W2)"
  formula <- stats::as.formula(formula_str)
  data_train <- data.frame(Y = Y, X)

  fit_glm <- stats::glm(
    formula,
    data = data_train,
    family = stats::gaussian(),
    maxit = 1000
  )

  pred <- stats::predict(fit_glm, newdata = newX, type = "response")

  fit <- list(object = fit_glm)
  class(fit) <- "SL.glm"
  out <- list(pred = pred, fit = fit)
  return(out)
}

# SuperLearner wrapper for glm with gaussian family and log-link
# Used as a misspecified model for the cond_exp_sq_outcome
SL.glm.gaussian.log <- function(Y, X, newX, ...) {
  formula_str <- "Y ~ A + W1 + W2"
  formula <- stats::as.formula(formula_str)
  data_train <- data.frame(Y = Y, X)

  fit_glm <- stats::glm(
    formula,
    data = data_train,
    family = stats::gaussian(link="log"),
    maxit = 1000
  )

  pred <- stats::predict(fit_glm, newdata = newX, type = "response")

  fit <- list(object = fit_glm)
  class(fit) <- "SL.glm"
  out <- list(pred = pred, fit = fit)
  return(out)
}

# SuperLearner wrappers for SL.hal9001
# num_knots = 10
SL.hal9001.nknots10 <- function(
    ...,
    max_degree = 2,
    smoothness_orders = 1,
    num_knots = 10) {
  return(SL.hal9001(
    ...,
    max_degree = max_degree,
    smoothness_orders = smoothness_orders,
    num_knots = num_knots)
  )
}
# clip to only keep positive predictions
SL.hal9001.nknots10.positive <- function(
    ...,
    max_degree = 2,
    smoothness_orders = 1,
    num_knots = 10) {
  lower <- 1e-4
  pred <- SL.hal9001(
    ...,
    max_degree = max_degree,
    smoothness_orders = smoothness_orders,
    num_knots = num_knots
  )

  return(pmax(pred, lower))
}

