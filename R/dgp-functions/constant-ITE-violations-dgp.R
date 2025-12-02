##########################
# Constant ITE violations DGP #
##########################

# Data generating process to uncover violations of the constant ITE assumption
constant_ITE_violations_dgp_fun <- function(n=1000, error_rate) {

  # Define predictor variables
  W1 <- stats::rnorm(n=n, mean=0, sd=1)
  W2 <- stats::rnorm(n=n, mean=0, sd=1)

  # Define treatment effect modifier variable
  V <- stats::rbinom(n=n, size=1, p=0.5)

  # Define treatment variable
  A <- stats::rbinom(n=n, size=1, p=0.5)

  # Compute mean of potential outcomes
  # We have set our DGP such that: E[Y(a)] = 1 - 2a + W1^2 + 2I(W2<0) + 4*a*V
  meanYA1 <- 1 - 2*1 + W1^2 + 2*as.numeric(W2<0) + 4*1*V
  meanYA0 <- 1 - 2*0 + W1^2 + 2*as.numeric(W2<0) + 4*0*V

  # Define potential outcomes
  YA1 <- stats::rnorm(n=n, mean=meanYA1, sd=1)
  YA0 <- stats::rnorm(n=n, mean=meanYA0, sd=1)

  # Compute outcome variable
  Y <- A*YA1 + (1-A)*YA0

  # We note here that Var(Y(1)) = 8 and Var(Y(0)) = 4 such that the
  # absolute differential variance is 4.

  # Define propensity score column
  ps <- rep(0.5, times=n)

  # Apply measurement error to V through variable U
  measurement_error_flag <- (stats::rbinom(n=n, size=1, p=error_rate) == 1)
  U <-  stats::rbinom(n=n, size=1, p=0.2)
  V[measurement_error_flag] <- U[measurement_error_flag]

  # Return a named list
  return(list(
    "Y" = Y,
    "A" = A,
    "W1" = W1,
    "W2" = W2,
    "V" = V,
    "ps" = ps
  ))
}
