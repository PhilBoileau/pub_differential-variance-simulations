##########################
# Method function generator #
##########################

# Takes a list of cmldiffvar arguments and returns a simChef method function
make_cmldiffvar_method <- function(cmldiffvar_args) {

  function(...) {
    # Convert DGP outputs to a data.frame
    dgp_args <- list(...)
    data <- as.data.frame(dgp_args)

    # Add data to cmldiffvar arguments
    all_args <- c(list(data = data), cmldiffvar_args)

    # If "ps" column exists, set propensity_score_var_name to "ps"
    if("ps" %in% colnames(data)) {
      all_args$propensity_score_var_name <- "ps"
    }

    # Call cmldiffvar with all arguments
    do.call(cmldiffvar, all_args)
  }
}
