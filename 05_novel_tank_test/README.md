# 05 - Novel tank diving test

`01_extract_ntdt_metrics.R` (run once, needs `CH6_RAW_DIR`) computes per-fish
metrics from the idtracker.ai trajectories (side view, 120 fps, one fish per
video). The tank surface, bottom and scale are located separately for each
session, because the camera position differed between ages. Positions are
binned to 10 Hz. Metrics over minutes 1-6 are time in the top half, freezing
(speed below 5 mm/s for at least 2 s), mean speed and latency to the top
half. Videos with fewer than 75% valid bins are excluded, and a fish filmed
twice keeps the better recording. Fish filmed at 20 months are numbered 1-5
in the video names and 2, 4, ..., 10 in the lab sheets, a mapping confirmed by
the agreement of the two measurements (r = 0.98).

`02_novel_tank_test.Rmd` analyses time in the top half from the lab's own
measurement at all three ages, with the idtracker.ai values at 9 and 20 months
as a check (r = 0.96 and 0.98 against the lab values). At 15 months the
idtracker.ai trajectories sit at one point on the tank floor in almost every
video, so tracking failed at that age and freezing and speed are analysed at
9 and 20 months only. Proportions are modelled with a beta distribution and
freezing as whether a fish froze at all, each with Treatment x Genotype x Age
and a tank random intercept.

Inputs `data/behaviour/ntdt_*.csv`, `data/behaviour/lab_ntdt_lifelong.csv`.
Outputs `results/tables/ntdt_*.csv`, panels `panel_ntdt_top_half`,
`panel_ntdt_freezing`, `panel_ntdt_tracking_qc`.
