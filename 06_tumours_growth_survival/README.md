# 06 - Ovarian tumours, body size and survival

`01_tumours_growth_survival.Rmd` analyses the end-of-experiment dissections of
the lifelong experiment (females, 13 per tank, three tanks per treatment x
genotype). Ovarian tumours were scored by eye as solid masses, with the
number of masses and the diameter class of the largest. No histology was
performed.

Tumour frequency varies strongly between tanks of the same group, so each
outcome (at least one tumour, multiple tumours) is modelled at fish level
with a tank random intercept and, separately, at tank level by quasi-binomial
regression on the 18 tank proportions. Contrasts against Control within
genotype are drawn on the figure only where the omnibus Treatment test has
p < 0.05. Body weight (adjusted for length), length and survival to the final
dissection are modelled in the same way.

Input `data/phenotypes/lifelong_dissections.xlsx`.
Outputs `results/tables/tumour_*.csv`, `body_size_*.csv`, `survival_*.csv`,
panels `panel_tumours`, `panel_body_weight`.
