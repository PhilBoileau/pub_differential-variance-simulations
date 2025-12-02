####################################################
# Saves true value for all scenarios #
####################################################


##########################
# Multiple robustness scenario #
##########################
# Compute true relative differential variance. Values are obtained by
# using the law of total variance:
# Var(Y(1)) = E[Var(Y(1))|W1, W2] + Var(E[Y(1)|W1,W2]) (resp. for Var(Y(0)))
varY1 <- 7.715
varY0 <- 3.113
mult_robst_true_value <- varY1/varY0
saveRDS(mult_robst_true_value, "configs/mult_robst_true_value.rds")

##########################
# Asymptotic linearity scenario #
##########################
# Compute true absolute differential variance. Values are obtained by
# using the law of total variance:
# Var(Y(1)) = E[Var(Y(1))|W1, W2] + Var(E[Y(1)|W1,W2]) (resp. for Var(Y(0)))
# We get that Var(Y(1)) = Var(Y(0)) = 4, thus true_value=0.
asympt_lin_true_value <- 0
saveRDS(asympt_lin_true_value, "configs/asympt_lin_true_value.rds")


##########################
# Constant ITE violations scenario #
##########################

# We note here that Var(Y(1)) = 8 and Var(Y(0)) = 4 such that the
# absolute differential variance is (sqrt(8) - 2).
