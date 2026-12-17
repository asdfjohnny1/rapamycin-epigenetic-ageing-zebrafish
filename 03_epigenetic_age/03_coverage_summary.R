# Per-sample coverage and global methylation of the rapamycin samples, from the Bismark coverage files before the
# strands are merged.
# Usage: Rscript 03_epigenetic_age/03_coverage_summary.R   (from the repository root, after: source hpc_config.sh)
# Input: SAMPLE_COV_DIR/<sample>.bismark.cov.gz
# Output: data/clock_outputs/coverage_summary.csv

suppressPackageStartupMessages(library(data.table))
cov_dir <- Sys.getenv("SAMPLE_COV_DIR")
files <- list.files(cov_dir, "\\.cov\\.gz$", full.names = TRUE)
if (!length(files)) stop("No coverage files in '", cov_dir, "' (linked by: bash run_epigenetic_age.sh merge)")

coverage <- rbindlist(lapply(files, function(f) {
  d <- fread(cmd = paste("gzip -dc", shQuote(f)), header = FALSE, select = c(4, 5, 6), col.names = c("pct", "meth", "unmeth"))
  d[, depth := meth + unmeth]
  data.table(sample = sub("\\..*", "", basename(f)), n_positions = nrow(d), median_depth = as.numeric(median(d$depth)),
             n_positions_5x = sum(d$depth >= 5), n_positions_10x = sum(d$depth >= 10),
             mean_meth_5x = mean(d$pct[d$depth >= 5]))
}))
fwrite(coverage, file.path("data", "clock_outputs", "coverage_summary.csv"))
message("Coverage of ", nrow(coverage), " samples")
