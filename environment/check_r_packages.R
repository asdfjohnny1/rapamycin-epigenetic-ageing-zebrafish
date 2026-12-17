# Stops with a list of the R packages of stage 03 that are missing or do not load.
# Usage: Rscript environment/check_r_packages.R [all]   (from the repository root; all checks every stage)
source(file.path("environment", "packages.R"))
packages <- if (identical(commandArgs(trailingOnly = TRUE), "all")) c(epigenetic_age, other_stages) else epigenetic_age
missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) {
  stop("Missing R packages: ", paste(missing, collapse = ", "), "\nInstall with: Rscript environment/R_dependencies.R", call. = FALSE)
}
message("All ", length(packages), " R packages are installed")
