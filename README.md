# Rapamycin, epigenetic age and ageing phenotypes in zebrafish

Code accompanying a study of dietary rapamycin in zebrafish (*Danio rerio*)
under two exposure regimes.

- **Aged experiment.** Wild-type fish given control, Low- or High-dose
  rapamycin feed from 18 months of age for 4 months, in two blocks with one
  tank per treatment per block. Pair spawning was tested before treatment and
  after 2 and 4 months, group locomotion was filmed at the same times, and
  fin clips taken after 2 and 4 months were profiled by RRBS and their age
  predicted with epigenetic clocks.
- **Lifelong experiment.** Wild-type and *msh2* heterozygous (allele
  sa22101) fish given the same feeds from 3 months of age, three tanks per
  treatment x genotype. Group locomotion was filmed from 5 to 19 months, the
  novel tank diving test run at 9, 15 and 20 months, and females dissected at
  the end for ovarian tumours, body size and fecundity.

The clocks were trained in two companion repositories,
`epigenetic-clock-zebrafish` and
`germline-ablation-epigenetic-ageing-zebrafish`. This repository applies them to
Bismark coverage files and starts the behaviour analyses from the idtracker.ai output.

## Stages

| Stage | Folder | What it does |
|---|---|---|
| 0 | [`00_setup/`](00_setup/) | Shared paths, palette, figure theme, design key and helpers |
| 1 | [`01_rapamycin_exposure/`](01_rapamycin_exposure/) | Whole-blood rapamycin after one meal |
| 2 | [`02_reproduction/`](02_reproduction/) | Pair spawning (aged) and embryo output (lifelong) |
| 3 | [`03_epigenetic_age/`](03_epigenetic_age/) | Application of the fin clocks of two companion studies, and the treatment effect on predicted age for the median of all clocks, the best clock and each clock |
| 4 | [`04_locomotion/`](04_locomotion/) | Group swimming metrics from trajectories, tank as the unit |
| 5 | [`05_novel_tank_test/`](05_novel_tank_test/) | Vertical position, freezing and speed in a novel tank |
| 6 | [`06_tumours_growth_survival/`](06_tumours_growth_survival/) | Ovarian tumours, body size and survival |
| 7 | [`07_final_manuscript_figures/`](07_final_manuscript_figures/) | Assembles main and supplementary figures |

Each stage folder has its own README. Stages 1-6 write tables to
`results/tables/` and figure panels to `results/`, and stage 7 reads those
panels.

## Running

```bash
git clone <this repository>
cd rapamycin-epigenetic-ageing-zebrafish
Rscript -e 'source("environment/R_dependencies.R")'
Rscript run_all.R
```

`run_all.R` renders stages 1-6 in order (HTML reports go to each stage's
`html/` folder) and then assembles the figures. `Rscript run_all.R 03` renders
one stage. Stage 3 needs the predicted ages in `data/clock_outputs/`, which are
made on a SLURM cluster. Set the paths in `hpc_config.sh`, then run

```bash
bash hpc_check_paths.sh
bash run_epigenetic_age.sh all
```

| Command | Does | Writes to |
|---|---|---|
| `bash run_epigenetic_age.sh all` | The three steps below as one chain of jobs | |
| `bash run_epigenetic_age.sh merge` | Strand merging of the coverage files | `clock_run/` |
| `bash run_epigenetic_age.sh predict` | Predicted ages and coverage summary | `data/clock_outputs/` |
| `bash run_epigenetic_age.sh analyse` | Stage 3 notebook | `results/` |
| `bash run_epigenetic_age.sh status` | Lists missing outputs | |

Job logs are written to `log/slurm/<run>/<job name>/`, with `<run>` set by
`LOG_RUN` (default `main`).

Two extraction scripts turn the idtracker.ai trajectories into the compact
tables in `data/` and are run once, separately, with `CH6_RAW_DIR` pointing at
the raw files.

```bash
CH6_RAW_DIR=/path/to/raw Rscript 04_locomotion/01_extract_locomotion_metrics.R
CH6_RAW_DIR=/path/to/raw Rscript 05_novel_tank_test/01_extract_ntdt_metrics.R
```

## Design and analysis principles

Every treatment in this study was applied to whole tanks. All models
therefore treat the tank, or the fish within a tank, as the unit, never
video frames, minute bins, CpGs or clock models. In the aged experiment each
treatment has one tank per block, so treatment and tank cannot be separated
and the smallest possible tank-level permutation p-value is 1/6. Results
from that experiment are reported as estimates with that limitation stated.

## Data

Inputs are described in [`data/`](data/README.md).
Raw RRBS reads are deposited at ENA under accession PRJEB102813.

## Environment

R 4.5 with the packages listed in
[`environment/packages.R`](environment/packages.R), installed with
`Rscript environment/R_dependencies.R`. Rendering
needs pandoc 2.8 or later (bundled with RStudio).

## Citation and licence

See [`CITATION.cff`](CITATION.cff). Code is released under the MIT licence
([`LICENSE`](LICENSE)).
