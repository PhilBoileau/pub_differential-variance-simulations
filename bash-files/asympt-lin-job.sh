#!/bin/bash
#SBATCH --account=#your account here
#SBATCH --job-name=asympt-lin-job
#SBATCH --output=asympt-lin-job_%j.out
#SBATCH --error=asympt-lin-job_%j.err
#SBATCH --time=00:50:00
#SBATCH --cpus-per-task=50
#SBATCH --mem=22G

# load required modules
module load r/4.5.0

# run job
R CMD BATCH --no-save --no-restore \
  meals/asymptotic-linearity-experiment.R \
  logs/asymptotic-linearity-experiment.Rout
