# 04 - Group locomotion

`01_extract_locomotion_metrics.R` (run once, needs `CH6_RAW_DIR`) computes
per-track metrics from the collated idtracker.ai trajectories of both
experiments.

- Videos were recorded at 240 fps (aged; lifelong 5 and 11 months) or 120 fps
  (lifelong 13-19 months). Positions are reduced to the median of each 0.1 s
  bin, which removes single-frame tracking errors and puts both frame rates
  on a common 10 Hz scale.
- GoPro chapters (m1, m2, ...) are placed end to end, and minutes 1-21 of each
  recording are analysed.
- The arena (235 mm) is located and scaled separately for each tank and age
  from the pooled positions of all fish.
- Steps faster than 600 mm/s are treated as tracking errors.
- Metrics are mean speed, peak speed (95th percentile), thigmotaxis (time
  within 20 mm of the wall), turning rate on steps faster than 20 mm/s and
  time moving (speed above 10 mm/s). Mean speed in minutes 2-6 and 16-21 is
  also written for comparison with the lab's own speed measurements.

`02_locomotion.Rmd` averages tracks within tank x age (identities are not
linked across videos) and tests treatment with the tank as the unit.

- Aged experiment, the change from baseline (Treatment x period, tank random
  intercept, block fixed) and a permutation over the 36 assignments of
  treatments to tanks within block.
- Lifelong experiment, Treatment x Genotype x Age with a tank random intercept
  by likelihood-ratio tests, plus the lab speed measurements at all six ages.

Recomputed speeds agree with the lab's independent speed measurements (r =
0.81-0.99 per session, ratio 0.97-1.19). Time moving is near 99% for almost
every track and does not discriminate between groups. In the lifelong
experiment the frame rate and camera height changed between 11 and 13 months,
so trends across that interval reflect recording conditions as well as age.
Trajectories at 8 months are absent from the tracking output.

Inputs `data/behaviour/locomotion_*.csv`, `data/behaviour/lab_speed_*.csv`.
Outputs `results/tables/locomotion_*.csv`, panels `panel_locomotion_aged`,
`panel_locomotion_lifelong`, `panel_locomotion_lab_agreement`.
