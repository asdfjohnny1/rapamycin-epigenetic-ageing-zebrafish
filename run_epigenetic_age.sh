#!/bin/bash
# Submits the epigenetic age stage (03_epigenetic_age) on SLURM.
# Usage (from the repository root): bash run_epigenetic_age.sh <step>
# Steps in run order
#   all      the three steps below as one chain of jobs
#   merge    links the coverage files of the 95 samples and merges the two strands of each CpG
#   predict  applies every clock of both sets and summarises coverage
#   analyse  runs the analysis notebook
#   status   lists missing outputs (check_outputs.sh)

set -euo pipefail
[[ -n "${1:-}" ]] || { sed -n '3,9p' "$0" >&2; exit 1; }
source hpc_config.sh
[[ "$1" == "status" ]] && exec bash check_outputs.sh
source slurm_log.sh

need() { [[ -f "$1" && -s "$1" ]] || { echo "Missing $1 (written by $2)" >&2; exit 1; }; }
clocks_ok() {
  local set root bench f
  for set in MULTITISSUE LONGITUDINAL; do
    root=${set}_DATA_ROOT; bench=${set}_BENCH_DIR
    for f in selected_clocks benchmark_table; do need "${!bench}/${f}.csv" "the clock benchmarking stage of its companion repository"; done
    [[ -d "${!root}/clock_fitting/fits" ]] || { echo "Missing ${!root}/clock_fitting/fits (set ${root} in hpc_config.sh)" >&2; exit 1; }
  done
}
# Links the coverage file of each sample into SAMPLE_COV_DIR and stops unless every sample has exactly one. Merged files
# of an earlier run are removed, because 01_merge_strands.R skips files that exist.
link_coverage() {
  local s f bad=0
  need "${GENOME_FASTA:-GENOME_FASTA}" "GENOME_FASTA in hpc_config.sh"
  rm -rf "${SAMPLE_COV_DIR:?}" "${MERGED_COV_DIR:?}"
  mkdir -p "$SAMPLE_COV_DIR"
  while read -r s; do
    f=$(compgen -G "${COV_DIR}/${s}[_.]*cov.gz" || true)
    if [[ "$f" != *$'\n'* && -s "$f" ]]; then
      ln -s "$(readlink -f "$f")" "${SAMPLE_COV_DIR}/${s}.bismark.cov.gz"
    else
      echo "${s}: needs one non-empty coverage file in ${COV_DIR}" >&2; bad=1
    fi
  done < data/metadata/rapamycin_sample_ids.txt
  (( bad == 0 )) || exit 1
  echo "Coverage files linked: $(ls "$SAMPLE_COV_DIR" | wc -l | tr -d ' ')"
}
merged_ok() {
  local s
  while read -r s; do need "${MERGED_COV_DIR}/${s}.bismark.cov.gz" "bash run_epigenetic_age.sh merge"; done < data/metadata/rapamycin_sample_ids.txt
}

case "$1" in
  all)
    clocks_ok; link_coverage
    merge=$(slurm_submit 03_epigenetic_age/submit_merge_strands.sh)
    pred=$(slurm_submit --dependency=afterok:${merge} 03_epigenetic_age/submit_apply_clocks.sh)
    ana=$(slurm_submit --dependency=afterok:${pred} 03_epigenetic_age/submit_epigenetic_age.sh)
    echo "Submitted strand merging ${merge}, clock application ${pred} and analysis ${ana}" ;;
  merge)
    link_coverage
    slurm_submit 03_epigenetic_age/submit_merge_strands.sh ;;
  predict)
    clocks_ok; merged_ok
    slurm_submit 03_epigenetic_age/submit_apply_clocks.sh ;;
  analyse)
    for f in predicted_ages.csv.gz applied_clocks.csv reference_ages.csv coverage_summary.csv; do need "data/clock_outputs/${f}" "bash run_epigenetic_age.sh predict"; done
    slurm_submit 03_epigenetic_age/submit_epigenetic_age.sh ;;
  *)
    sed -n '3,9p' "$0" >&2; exit 1 ;;
esac
