##########################
# Asymptotic linearity DGP #
##########################

# Data generating process to identify asymptotic linearity
asymptotic_linearity_dgp_fun <- function(n=1000){

  # Define confounder variables
  W1 <- stats::rnorm(n=n, mean=0, sd=1)
  W2 <- stats::rnorm(n=n, mean=0, sd=1)

  # Compute propensity score
  pA <- stats::plogis(q = (1 + W1 + W2)/4)

  # Define treatment variable
  A <- stats::rbinom(n=n, size=1, p=pA)

  # Compute mean of potential outcomes
  # We have set our DGP such that: E[Y(a)] = 1 - 2a + W1^2 + 2I(W2<0)
  meanYA1 <- 1 - 2*1 + W1 + 2*as.numeric(W2<0)
  meanYA0 <- 1 - 2*0 + W1 + 2*as.numeric(W2<0)

  # Define potential outcomes
  YA1 <- stats::rnorm(n=n, mean=meanYA1, sd=1)
  YA0 <- stats::rnorm(n=n, mean=meanYA0, sd=1)

  # Compute outcome variable
  Y <- A*YA1 + (1-A)*YA0

  # Return a named list
  return(list(
    "Y" = Y,
    "A" = A,
    "W1" = W1,
    "W2" = W2
  ))
}
