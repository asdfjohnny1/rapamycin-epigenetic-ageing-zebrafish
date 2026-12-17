#!/bin/bash
# Runs the epigenetic age notebook (04_epigenetic_age.Rmd).
# Submitted from the repository root by run_epigenetic_age.sh.

#SBATCH --job-name=rapa_epigenetic_age
#SBATCH --partition=hmem
#SBATCH --qos=hmem
#SBATCH --mem=16G
#SBATCH --cpus-per-task=1
#SBATCH --time=01:00:00
#SBATCH -o log/%x-%j.out
#SBATCH -e log/%x-%j.err

set -euo pipefail
cd "$SLURM_SUBMIT_DIR"
source hpc_config.sh
module purge
module load gcc/11.1.0
module load R/4.5.1
export LC_ALL=en_US.UTF-8
Rscript run_all.R 03
