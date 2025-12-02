#!/bin/bash
#SBATCH --account=#your account here
#SBATCH --job-name=mult-robst-job
#SBATCH --output=mult-robst-job_%j.out
#SBATCH --error=mult-robst-job_%j.err
#SBATCH --time=04:00:00
#SBATCH --cpus-per-task=10
#SBATCH --mem=10G

# load required modules
module load r/4.5.0

# run job
R CMD BATCH --no-save --no-restore \
  meals/multiple-robustness-experiment.R \
  logs/multiple-robustness-experiment.Rout

