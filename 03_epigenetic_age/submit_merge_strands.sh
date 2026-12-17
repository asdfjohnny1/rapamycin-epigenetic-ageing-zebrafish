#!/bin/bash
# Merges the two strands of each CpG in the coverage files of the rapamycin samples (01_merge_strands.R).
# Submitted from the repository root by run_epigenetic_age.sh.

#SBATCH --job-name=rapa_merge_strands
#SBATCH --partition=hmem
#SBATCH --qos=hmem
#SBATCH --mem=96G
#SBATCH --cpus-per-task=8
#SBATCH --time=12:00:00
#SBATCH -o log/%x-%j.out
#SBATCH -e log/%x-%j.err

set -euo pipefail
cd "$SLURM_SUBMIT_DIR"
source hpc_config.sh
module purge
module load gcc/11.1.0
module load R/4.5.1
export LC_ALL=en_US.UTF-8
# Stops here if a package or clock file is missing
Rscript environment/check_r_packages.R
Rscript 03_epigenetic_age/02_apply_clocks.R check
Rscript 03_epigenetic_age/01_merge_strands.R "$SAMPLE_COV_DIR" "$MERGED_COV_DIR"
