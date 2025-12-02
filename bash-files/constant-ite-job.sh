#!/bin/bash
#SBATCH --account=#your account here
#SBATCH --job-name=constant-ite-job
#SBATCH --output=constant-ite-job_%j.out
#SBATCH --error=constant-ite-job_%j.err
#SBATCH --time=02:30:00
#SBATCH --cpus-per-task=50
#SBATCH --mem=35G

# load required modules
module load r/4.5.0

# run job
R CMD BATCH --no-save --no-restore \
  meals/constant-ITE-violations-experiment.R \
  logs/constant-ITE-violations-experiment.Rout
