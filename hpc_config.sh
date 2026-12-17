# Paths used by every HPC job in this repository. Edit here, then check them
# with: bash hpc_check_paths.sh
# Values set here replace any variable of the same name already set in the terminal.

# Bismark coverage files (*.cov.gz) of the 95 rapamycin samples, with file names starting with the sample ID (ZD0197b_...)
export COV_DIR=${PWD}/data

# Two clock sets. For each, the DATA_ROOT of its companion repository (fits and feature matrices) and the folder with
# selected_clocks.csv and benchmark_table.csv of the same run.
# multitissue: caudal fin clocks of epigenetic-clock-zebrafish
export MULTITISSUE_DATA_ROOT=/gpfs/afm/IMMLER_S_School_Bio_sciences/JCDC/Chapter_3_4_Multitissue_clock/literature_design_run
export MULTITISSUE_BENCH_DIR=/gpfs/home/jah14xyu/epigenetic_clock/multitissue_and_methods/github_repo/results/clock_benchmarking
# longitudinal: fin clocks of germline-ablation-epigenetic-ageing-zebrafish
export LONGITUDINAL_DATA_ROOT=/gpfs/afm/IMMLER_S_School_Bio_sciences/JCDC/Chapter_5_Longitudinal_clock/literature_design_run
export LONGITUDINAL_BENCH_DIR=/gpfs/home/jah14xyu/epigenetic_clock/Dnd1_clocks/github_repo/results/clock_benchmarking
# GRCz11 FASTA used for the clocks; gives the CpG positions used to merge the two strands of each CpG
export GENOME_FASTA=$(ls /gpfs/afm/IMMLER_S_School_Bio_sciences/JCDC/Chapter_3_4_Multitissue_clock/pre_processing_data/application/Bismark/genome/*.fa* 2>/dev/null | head -n 1)

# Intermediate files of this repository
export RUN_DIR=${PWD}/clock_run
# Links to the coverage files of the 95 samples, made by run_epigenetic_age.sh
export SAMPLE_COV_DIR=${RUN_DIR}/sample_cov
# Coverage files with both strands of each CpG merged, written by 03_epigenetic_age/01_merge_strands.R
export MERGED_COV_DIR=${RUN_DIR}/merged_cov

# Slurm log folder of this run (log/slurm/<LOG_RUN>/<job name>/)
export LOG_RUN=${LOG_RUN:-main}

export TMPDIR=${RUN_DIR}/tmp
mkdir -p "$TMPDIR" log 2>/dev/null || true
