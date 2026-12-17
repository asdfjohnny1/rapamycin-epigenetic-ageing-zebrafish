# 03 - Epigenetic age

Applies the fin clocks of two companion repositories to the 95 fin samples of the aged experiment and tests whether rapamycin changes predicted age. The clocks are used as fitted on the training fish of each study, 3,750 configurations in each. No clock is fitted to the rapamycin samples.

| Clock set | Repository | Training samples |
|---|---|---|
| `multitissue` | `epigenetic-clock-zebrafish` | 45 caudal fin samples, one per fish, from two sequencing runs. All training fish older than 6 months are from run 1 |
| `longitudinal` | `germline-ablation-epigenetic-ageing-zebrafish` | 67 fin samples from 35 germline-ablated and control fish at 4, 10, 16 and 22 months, all from run 2 |

The rapamycin samples are from run 2. Each set gives two predictions per sample.

| Prediction | Meaning |
|---|---|
| All clocks (median) | Median prediction over all clocks of the set, which does not depend on the choice of one clock |
| Best clock | The clock with the lowest training error in its study |

## Scripts

| Script | Does | Writes |
|---|---|---|
| `01_merge_strands.R` | Adds up the reads of the two strands of each CpG, with the code used for the training samples | `$MERGED_COV_DIR` |
| `02_apply_clocks.R` | Rebuilds the features of every clock from the merged files and predicts age. With the argument `check` it only reports whether every fit and matrix exists | `data/clock_outputs/predicted_ages.csv.gz`, `applied_clocks.csv`, and `reference_ages.csv` with the testing fish of each companion study |
| `03_coverage_summary.R` | Coverage and global methylation per sample, before the strands are merged | `data/clock_outputs/coverage_summary.csv` |
| `04_epigenetic_age.Rmd` | Analysis and figure panels | `results/tables/epigenetic_*.csv`, panel `panel_clock_validity` for both sets, and for each set (suffix `_multitissue` or `_longitudinal`) `panel_clock_validity`, `panel_epigenetic_treatment_all_clocks`, `panel_epigenetic_treatment_best_clock`, `panel_per_clock_effects`, `panel_effect_by_clock_error`, `panel_effect_by_design` |

## Running on the HPC

Put the Bismark coverage files in `data/`, or set `COV_DIR` in `hpc_config.sh` to their folder. File names start with the sample ID (`data/metadata/rapamycin_sample_ids.txt`). The clock fits and matrices are read from `MULTITISSUE_DATA_ROOT` and `LONGITUDINAL_DATA_ROOT`, and the clock tables from `MULTITISSUE_BENCH_DIR` and `LONGITUDINAL_BENCH_DIR`. The two folders of a set must come from the same run of its pipeline.

```bash
bash hpc_check_paths.sh
bash run_epigenetic_age.sh all
bash run_epigenetic_age.sh status
```

`all` chains `merge`, `predict` and `analyse`, which can also be run one at a time. With the four files of `data/clock_outputs/` in place, the notebook runs on any computer with `Rscript run_all.R 03`.

## Applying the clocks

Only CpGs with at least the minimum coverage of the clock are used. A single CpG is its percent methylation, a tile pools the read counts of the CpGs of the training single-CpG matrix that fall inside it, and a cluster is the mean methylation of its CpGs. Features without data are set to 0, as in training. Predicted age is the intercept plus the weighted sum of the features, converted back from the transformed age scale.

A zero for a feature that is usually methylated moves the predicted age. The share of features set to 0 is therefore reported for every sample, and a second prediction uses the mean of the training fish in place of the zeros.

## Analysis

Every step is done for both clock sets.

1. Design (four sampling sessions, 8 fish per treatment per session except one with 7, plate layout) and the samples whose recorded clip date is that of a different session. Samples without any position with at least 5 reads cannot be read by any clock and are removed (`epigenetic_samples_without_coverage.csv`).
2. Share of clock features without data, and predicted age with zeros against training means.
3. Predicted against chronological age, with the testing fish of each companion study as reference.
4. Treatment effect on Δ-Age for both predictions, with samples as the unit and session and sex as covariates, by F-test and by permuting treatment labels among tanks within block. The smallest attainable permutation p is 1/6.
5. The same test without samples with a conflicting clip date, without samples lacking more than 10% of the clock features, with training means for missing features, and by time point.
6. The same model for every clock. Effects are described by their median and spread, against the testing error of the clock and by clock design option. The clocks share fish and features and are not independent tests, so the share with p < 0.05 is compared with the share found after relabelling the tanks.
