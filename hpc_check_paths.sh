#!/bin/bash
# Reports whether each input in hpc_config.sh exists, how many samples have a coverage file, whether every clock to be
# applied has its fit and feature matrix, and which R packages are missing. Run from the repository root.

source hpc_config.sh
bad=0
check() {
  if [[ -n "$2" && -e "$2" ]]; then echo "OK       $1: $2"; else echo "MISSING  $1: ${2:-not set}"; bad=$((bad + 1)); fi
}
check COV_DIR "$COV_DIR"
check GENOME_FASTA "$GENOME_FASTA"
for set in MULTITISSUE LONGITUDINAL; do
  root=${set}_DATA_ROOT; bench=${set}_BENCH_DIR
  check "${set} fits" "${!root}/clock_fitting/fits"
  check "${set} feature_matrices" "${!root}/clock_fitting/feature_matrices"
  for f in selected_clocks benchmark_table; do check "${set} ${f}" "${!bench}/${f}.csv"; done
done

n=0; total=0
while read -r s; do
  total=$((total + 1))
  found=$({ compgen -G "${COV_DIR}/${s}[_.]*cov.gz" || true; } | wc -l | tr -d ' ')
  if [[ "$found" == 1 && -s $(compgen -G "${COV_DIR}/${s}[_.]*cov.gz") ]]; then n=$((n + 1))
  else echo "MISSING  ${s}: ${found} coverage files, expected 1 that is not empty"; bad=$((bad + 1)); fi
done < data/metadata/rapamycin_sample_ids.txt
echo "Samples with one coverage file: ${n} of ${total}"

# R does not start on every login node; the first job repeats both R checks on a compute node
if module load gcc/11.1.0 R/4.5.1 2>/dev/null; then :; fi
if Rscript -e 'invisible()' > /dev/null 2>&1; then
  Rscript environment/check_r_packages.R || bad=$((bad + 1))
  Rscript 03_epigenetic_age/02_apply_clocks.R check || bad=$((bad + 1))
else
  echo "SKIPPED  R packages and clock files: R does not start on $(hostname). The first job checks them."
fi
echo
if (( bad == 0 )); then echo "Ready: bash run_epigenetic_age.sh all"; else echo "${bad} problems to solve before running"; exit 1; fi
