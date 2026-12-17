# Installs the packages used by this repository (R 4.5).
# Usage: Rscript environment/R_dependencies.R   (from the repository root)
source(file.path("environment", "packages.R"))
missing <- setdiff(c(epigenetic_age, other_stages), rownames(installed.packages()))
repos <- getOption("repos")
if (identical(unname(repos["CRAN"]), "@CRAN@")) options(repos = c(CRAN = "https://cloud.r-project.org"))
install.packages(setdiff(missing, "Biostrings"))
if ("Biostrings" %in% missing) {
  if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager")
  BiocManager::install("Biostrings", update = FALSE, ask = FALSE)
}
