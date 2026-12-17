# Renders every analysis stage in order and assembles the manuscript figures.
# Each notebook's HTML report is written to an html/ folder inside its stage when pandoc is available.
# The scripts that need the large raw inputs (03_epigenetic_age/01 to 03, 04_locomotion/01_*,
# 05_novel_tank_test/01_*) are run separately.
# Usage: Rscript run_all.R [stage number ...]   (for example 03; without one, every stage and the figures)

stages <- c(
  "01_rapamycin_exposure/01_blood_concentration.Rmd",
  "02_reproduction/01_reproduction.Rmd",
  "03_epigenetic_age/04_epigenetic_age.Rmd",
  "04_locomotion/02_locomotion.Rmd",
  "05_novel_tank_test/02_novel_tank_test.Rmd",
  "06_tumours_growth_survival/01_tumours_growth_survival.Rmd"
)
only <- commandArgs(trailingOnly = TRUE)
if (!all(only %in% substr(stages, 1, 2))) stop("Unknown stage: ", paste(setdiff(only, substr(stages, 1, 2)), collapse = ", "))
if (length(only)) stages <- stages[substr(stages, 1, 2) %in% only]

for (rmd in stages) {
  path <- here::here(rmd)
  message("Rendering ", rmd)
  if (rmarkdown::pandoc_available()) {
    rmarkdown::render(path, output_dir = file.path(dirname(path), "html"),
                      envir = new.env(), quiet = TRUE)
  } else {
    # Without pandoc the code is run as a script; printed results go to the job log
    script <- knitr::purl(path, output = tempfile(fileext = ".R"), quiet = TRUE)
    source(script, local = new.env(), echo = TRUE, max.deparse.length = 200)
  }
}

if (!length(only)) source(here::here("07_final_manuscript_figures", "01_assemble_figures.R"))
