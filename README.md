# Simulation Code for "Assumption-Lean Differential Variance Inference for Heterogeneous Treatment Effect Detection"

> [Philippe Boileau](https://pboileau.ca/), Hani Zaki, Gabriele Lileikyte,
Niklas Nielsen, Patrick Lawler, and Mireille Schnitzer

 
This repository contains the code required to reproduce, and even extend, the
numerical experiments presented in the *Assumption-Lean Differential Variance
Inference for Heterogeneous Treatment Effect Detection*. These simulations rely
on the [`simChef`](https://github.com/Yu-Group/simChef) `R` package's flexible
framework.

Here's a brief description of the repository's contents:

- `R/`: Where all of the `R` code is saved and organized in the following
  sub-directories.
  - `R/dgp-functions/`: Data-generating process functions.
  - `R/method-functions/`: Functions implementing (or wrapping existing
    implementations of) the considered methods.
  - `R/eval-functions/`: Functions for summarizing the simulation study results.
  - `R/viz-functions/`: Result visualization functions.
  - `R/helpers`: Miscellaneous helper functions.
- `configs/`: Configuration files for defining the causal machine learning
  estimators' hyperparameters and storing simulation experiment
  hyperparameters.
- `meals/`: Scripts defining the various simulation experiments.
- `bash-files/`: Bash scripts that run the contents of `R/meals/` in a high
  performance computing environment using the SLURM workload manager.
- `logs/`: An empty folder for collecting messages output by the SLURM worload
  manager.
- `outputs/`: A folder for collecting simulation study results.
