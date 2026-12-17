# 07 - Final manuscript figures

`01_assemble_figures.R` combines the panel objects saved by stages 01-06
(`results/panel_*.rds`) into the manuscript figures in `figures/`.

| Figure | Panels | Source stage |
|---|---|---|
| Figure 1 | A blood rapamycin; B pair spawning before and after 2 months of treatment | 01, 02 |
| Figure 2, one file per clock set | A Δ-Age by treatment, median of all clocks; B Δ-Age by treatment, best clock; C predicted against chronological age; D treatment effect per clock, with the best clock as a diamond | 03 |
| Figure 3 | Ovarian tumours per tank, any and multiple | 06 |
| Figure 4 | A aged group locomotion; B lifelong group locomotion; C novel tank top-half time | 04, 05 |
| Supplementary Figure 1 | A recomputed against lab speed; B novel tank tracking by age | 04, 05 |
| Supplementary Figure 2 | A females that spawned; B embryos per spawning female; C weight at length | 02, 06 |
| Supplementary Figure 3 | Novel tank freezing | 05 |
| Supplementary Figure 4, one file per clock set | A treatment effect per clock against the testing error of the clock; B treatment effect by clock design option | 03 |
| Supplementary Figure 5 | Predicted against chronological age for both clock sets, median of all clocks and best clock | 03 |

```bash
Rscript 07_final_manuscript_figures/01_assemble_figures.R
```
