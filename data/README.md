# Data

| Path | Contents |
|---|---|
| `metadata/final_metadata_uniqueID_new.xlsx` | Sample sheet for all RRBS samples of the project. Rows with `Clock == "rapamycin"` are this study (sequencing ID, block, time point, treatment, sex, age in days, clip date, plate well) |
| `metadata/tank_key.csv` | Experiment, block, treatment and genotype of every tank |
| `metadata/rapamycin_sample_ids.txt` | Sequencing IDs of the 95 samples of this study |
| `phenotypes/blood_rapamycin.csv` | Whole-blood rapamycin (ng/ml) of pooled samples |
| `phenotypes/aged_reproduction.xlsx` | Aged experiment pair-spawning sheet. `Experiment` is the tank code, `Fish` the focal fish within tank (`Dead` marks an empty slot), egg counts alive and dead at 2 h and 24 h |
| `phenotypes/lifelong_reproduction.xlsx` | Lifelong experiment embryos per female |
| `phenotypes/lifelong_dissections.xlsx` | Lifelong experiment end-point dissections. Survival, length, weight, ovarian tumours (first `Large tumours` column), size class of the largest tumour, multiple tumours |
| `clock_outputs/predicted_ages.csv.gz` | Written by `03_epigenetic_age/02_apply_clocks.R`. Predicted age (months) of each sample by each clock of both clock sets, the share of clock features without data, and the predicted age with training means for those features |
| `clock_outputs/applied_clocks.csv` | Written by the same script. Design, number of features and accuracy of each clock in the companion study |
| `clock_outputs/reference_ages.csv` | Written by the same script. Predicted age of the testing fish of each companion study, by the median of all clocks and by the best clock |
| `clock_outputs/coverage_summary.csv` | Written by `03_epigenetic_age/03_coverage_summary.R`. Sequencing depth and mean methylation per sample |
| `behaviour/locomotion_track_metrics.csv` | Group locomotion metrics per identity x video, written by `04_locomotion/01_extract_locomotion_metrics.R` |
| `behaviour/locomotion_video_qc.csv` | Frame rate, chapter offset and arena calibration of each locomotion video |
| `behaviour/ntdt_fish_metrics.csv` | Novel tank metrics per video, written by `05_novel_tank_test/01_extract_ntdt_metrics.R` |
| `behaviour/ntdt_session_geometry.csv` | Tank surface, bottom, midline and scale per novel tank session |
| `behaviour/lab_speed_aged.csv`, `lab_speed_lifelong.csv` | The lab's own per-fish swimming speed (mm/s) in minutes 2-6 and 16-21 |
| `behaviour/lab_ntdt_lifelong.csv` | The lab's own novel tank results per fish. `Half` is the proportion of time in the top half |

Genotype codes in the raw files are `ABWT` (wild type) and `TUGMxABWT`
(*msh2* sa22101 heterozygous).

Not included because of size. Raw RRBS reads are at ENA (PRJEB102813). The
Bismark coverage files and the collated idtracker.ai trajectories (14 GB) are
archived separately.
