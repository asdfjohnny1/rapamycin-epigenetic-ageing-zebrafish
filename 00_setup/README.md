# 00 - Setup

`00_config.R` is sourced at the top of every notebook and script. It defines

- paths to every input in `data/`, to the `results/` output folder and to the
  large raw inputs (`CH6_RAW_DIR`, default `raw/`, not part of the repository)
- the treatment palette (Control `#D95F02`, Low `#17836A`, High `#7570B3`) and
  the shared `plot_theme`
- `halfeye()` and `treatment_halfeye()`, the half-violins used for
  distributions, with one point per experimental unit and n labels
- helpers that draw significance brackets from model-based contrasts against
  Control, only where p < 0.05
- `lrt_table()`, likelihood-ratio tests for a two-factor model with interaction
- `load_tank_key()`, which reads `data/metadata/tank_key.csv`, the single
  source for each tank's experiment, block, treatment and genotype
