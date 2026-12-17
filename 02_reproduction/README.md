# 02 - Reproduction

`01_reproduction.Rmd` analyses two datasets.

**Aged experiment, pair spawning.** Each focal fish was paired with a younger
untreated partner on two consecutive days, before treatment and after 2 and 4
months. The notebook first checks the sheet itself. Two round-2 sheets
(block 1 at 4 months, block 2 at 2 months) are cell-for-cell copies of round
1 and are dropped, and three rows whose treatment label disagrees with their
tank code are reported and assigned by tank code. The outcome is spawning in
round 1 at 2 months, modelled per sex by Firth-penalised logistic regression
(finite estimates when a group has no spawning) with the fish's baseline
spawning and block as covariates. Fisher's exact tests and the baseline
balance are reported alongside. No pair spawned at 4 months in any group.

**Lifelong experiment, embryo output.** Embryos per female. Entries recorded
as `NA` are treated as missing. Whether a female spawned (binomial) and
embryos per spawning female (negative binomial) are modelled with
Treatment x Genotype and a tank random intercept.

Inputs `data/phenotypes/aged_reproduction.xlsx`,
`data/phenotypes/lifelong_reproduction.xlsx`, `data/metadata/tank_key.csv`.
Outputs `results/tables/aged_*.csv`, `lifelong_reproduction_*.csv`, panels
`panel_aged_spawning`, `panel_lifelong_spawning`, `panel_lifelong_embryos`.
