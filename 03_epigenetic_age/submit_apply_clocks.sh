#!/bin/bash
# Applies every clock of both sets to the merged coverage files and summarises coverage (02_apply_clocks.R, 03_coverage_summary.R).
# Submitted from the repository root by run_epigenetic_age.sh.

#SBATCH --job-name=rapa_apply_clocks
#SBATCH --partition=hmem
#SBATCH --qos=hmem
#SBATCH --mem=64G
#SBATCH --cpus-per-task=1
#SBATCH --time=06:00:00
#SBATCH -o log/%x-%j.out
#SBATCH -e log/%x-%j.err

set -euo pipefail
cd "$SLURM_SUBMIT_DIR"
source hpc_config.sh
module purge
module load gcc/11.1.0
module load R/4.5.1
export LC_ALL=en_US.UTF-8
Rscript 03_epigenetic_age/02_apply_clocks.R
Rscript 03_epigenetic_age/03_coverage_summary.R
