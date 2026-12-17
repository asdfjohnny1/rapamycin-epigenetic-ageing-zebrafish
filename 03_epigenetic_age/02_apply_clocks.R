# Applies every fin clock of two companion repositories, as fitted on their training fish, to the rapamycin samples:
# multitissue (epigenetic-clock-zebrafish) and longitudinal (germline-ablation-epigenetic-ageing-zebrafish).
# Features are rebuilt from coverage files with both strands of each CpG merged, using only CpGs with at least the
# clock's minimum coverage. A single CpG is its percent methylation, a tile pools the read counts of the CpGs of the
# training single-CpG matrix that fall in it, and a cluster is the mean methylation of its CpGs.
# Features without data are set to 0, as in training. A second prediction sets them to the mean of the training fish
# instead, to show how much the zeros matter.
# Usage: Rscript 03_epigenetic_age/02_apply_clocks.R [check]   (from the repository root, after: source hpc_config.sh)
#   check only reports whether the fit and matrices of every clock exist
# Input: MERGED_COV_DIR/<sample>.bismark.cov.gz, <SET>_BENCH_DIR, <SET>_DATA_ROOT/clock_fitting
# Output: data/clock_outputs/predicted_ages.csv.gz (sample x clock), applied_clocks.csv (one row per clock) and
#   reference_ages.csv (predicted age of the testing fish of each companion study, which no clock was fitted to)

suppressPackageStartupMessages({ library(data.table); library(readxl) })
env_path <- function(x) { v <- Sys.getenv(x); if (v == "") stop(x, " is not set; run from the repository root after: source hpc_config.sh"); v }

check_only <- identical(commandArgs(trailingOnly = TRUE), "check")
cov_dir   <- env_path("MERGED_COV_DIR")
out_dir   <- file.path("data", "clock_outputs")
meta_file <- file.path("data", "metadata", "final_metadata_uniqueID_new.xlsx")
id_file   <- file.path("data", "metadata", "rapamycin_sample_ids.txt")

# ---- Clocks ------------------------------------------------------------------
sets <- data.table(clock_set = c("multitissue", "longitudinal"), scope = c("Fin_clip_caudal", "Longitudinal_fin"))
cols <- c("clock_set", "task_id", "aggregation", "feature_set", "coverage", "r2_threshold", "family", "age_transform",
          "n_selected", "training_medae", "training_r", "testing_medae", "testing_r", "selected")

read_clock_set <- function(set, set_scope) {
  bench_dir <- env_path(paste0(toupper(set), "_BENCH_DIR"))
  fitting <- file.path(env_path(paste0(toupper(set), "_DATA_ROOT")), "clock_fitting")
  read_bench <- function(name) {
    f <- file.path(bench_dir, name)
    if (!file.exists(f)) stop("Missing ", f, " (written by the clock benchmarking stage of the companion repository)")
    fread(f, colClasses = list(character = c("r2_threshold", "coverage")))[scope == set_scope]
  }
  best <- read_bench("selected_clocks.csv")$task_id
  d <- read_bench("benchmark_table.csv")[status == "clock" & n_selected > 0]
  if (length(best) != 1 || !best %in% d$task_id) stop("The selected clock of ", bench_dir, " is not in benchmark_table.csv")
  d[, `:=`(clock_set = set, selected = task_id == best)]
  d[, ..cols][, `:=`(fit_file = file.path(fitting, "fits", paste0(task_id, ".rds")),
                     matrix_file = file.path(fitting, "feature_matrices", paste0(sub("__.*", "", task_id), ".rds")),
                     point_file = file.path(fitting, "feature_matrices", paste0(set_scope, "_point_", coverage, ".rds")))][]
}
clocks <- rbindlist(Map(read_clock_set, sets$clock_set, sets$scope))
need <- unique(c(clocks$fit_file, clocks$matrix_file, clocks[grepl("^Tile", aggregation), point_file]))
absent <- need[!file.exists(need)]
if (length(absent)) stop(length(absent), " clock files are missing, for example:\n", paste(head(absent, 10), collapse = "\n"))
message("Clocks to apply, all fits and matrices found: ", paste(clocks[, .N, by = clock_set][, paste(clock_set, N)], collapse = ", "))
if (check_only) quit(status = 0)

# ---- Samples -----------------------------------------------------------------
samples <- as.data.table(read_excel(meta_file))[Clock == "rapamycin", Sanger_new_ID]
if (!setequal(samples, readLines(id_file))) stop(id_file, " does not list the rapamycin samples of ", meta_file)
samples <- sort(samples)
cov_files <- file.path(cov_dir, paste0(samples, ".bismark.cov.gz"))
if (any(!file.exists(cov_files))) stop("Missing merged coverage files (written by 03_epigenetic_age/01_merge_strands.R): ",
                                       paste(samples[!file.exists(cov_files)], collapse = ", "))
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# ---- Clock features ----------------------------------------------------------
# Inverse of the age transforms. horvath_<k> is log-linear with adult age k (months).
inverse_age <- function(name) {
  if (name == "none") return(identity)
  if (name == "log") return(exp)
  if (!grepl("^horvath_[0-9.]+$", name)) stop("Unknown age_transform: ", name)
  k <- as.numeric(sub("horvath_", "", name))
  function(z) ifelse(z <= 0, (k + 1) * exp(z) - 1, z * (k + 1) + k)
}

feature_coords <- function(f) {
  p <- tstrsplit(f, ":")
  data.table(feature = f, chr = p[[1]], start = as.integer(p[[2]]), end = as.integer(p[[3]]))
}

# CpG positions of each training single-CpG matrix, read once
point_files <- unique(clocks[grepl("^Tile", aggregation), point_file])
point_cpgs <- lapply(setNames(point_files, point_files), function(f) {
  feature_coords(colnames(readRDS(f)$x))[, .(chr, pos = start, pos2 = start)]
})

# For the clocks of one matrix: their coefficients, the CpGs behind every feature they use, how CpGs are combined
# ("counts" pools reads, "mean" averages percentages) and the mean of each feature over the training fish
load_matrix <- function(d) {
  fits <- lapply(setNames(d$fit_file, d$task_id), readRDS)
  mat <- readRDS(d$matrix_file[1])
  feats <- feature_coords(unique(unlist(lapply(fits, function(f) f$coefficients$feature))))
  if (d$aggregation[1] == "Single CpG") {
    map <- feats[, .(feature, chr, pos = start)]
  } else if (d$aggregation[1] == "Cluster") {
    m <- mat$clusters[feature %in% feats$feature]
    map <- cbind(m[, .(feature)], feature_coords(m$cpg)[, .(chr, pos = start)])
  } else {
    map <- point_cpgs[[d$point_file[1]]][feats, on = .(chr, pos >= start, pos2 <= end), nomatch = NULL, .(feature, chr, pos = x.pos)]
  }
  if (!all(feats$feature %in% map$feature)) stop(d$matrix_file[1], ": a clock feature has no CpGs in the training matrix")
  training <- fits[[1]]$predictions[set == "training", sample]
  list(clocks = d, map = map, features = feats$feature,
       combine = if (d$aggregation[1] == "Cluster") "mean" else "counts",
       min_coverage = as.integer(sub("min", "", d$coverage[1])),
       training_mean = colMeans(mat$x[training, feats$feature, drop = FALSE], na.rm = TRUE),
       fits = lapply(fits, `[`, c("coefficients", "intercept")),
       testing = rbindlist(lapply(fits, function(f) f$predictions[set == "testing", .(sample, age, predicted_age)]), idcol = "task_id"))
}
loaded <- lapply(split(clocks, by = "matrix_file"), load_matrix)
message("Loaded the clocks of ", length(loaded), " feature matrices")

# ---- Coverage of the CpGs used by any clock ----------------------------------
used <- unique(rbindlist(lapply(loaded, function(m) m$map[, .(chr, pos)])))
reads <- lapply(setNames(cov_files, samples), function(f) {
  d <- fread(cmd = paste("gzip -dc", shQuote(f)), header = FALSE, select = c(1, 2, 5, 6),
             col.names = c("chr", "pos", "c", "u"), colClasses = list(character = 1))
  if (!nrow(d)) stop("No CpGs in ", f)
  d[used, on = .(chr, pos), nomatch = NULL][, cov := c + u]
})

# ---- Prediction --------------------------------------------------------------
predict_matrix <- function(m) {
  x <- t(vapply(reads, function(d) {
    hit <- d[cov >= m$min_coverage][m$map, on = .(chr, pos), nomatch = NULL]
    val <- if (m$combine == "counts") hit[, .(v = 100 * sum(c) / sum(cov)), by = feature] else hit[, .(v = mean(100 * c / cov)), by = feature]
    val$v[match(m$features, val$feature)]
  }, numeric(length(m$features))))
  if (length(m$features) == 1) x <- t(x)
  dimnames(x) <- list(samples, m$features)
  missing <- is.na(x)
  zero <- x; zero[missing] <- 0
  mean_filled <- x; mean_filled[missing] <- m$training_mean[col(x)[missing]]
  rbindlist(lapply(seq_len(nrow(m$clocks)), function(i) {
    fit <- m$fits[[i]]
    inverse <- inverse_age(m$clocks$age_transform[i])
    f <- fit$coefficients$feature
    age <- function(x) inverse(fit$intercept + as.vector(x[, f, drop = FALSE] %*% fit$coefficients$coefficient))
    data.table(sample = samples, clock_set = m$clocks$clock_set[i], task_id = m$clocks$task_id[i], predicted_age = age(zero),
               filled_share = rowMeans(missing[, f, drop = FALSE]), predicted_age_training_mean = age(mean_filled))
  }))
}
predicted <- rbindlist(lapply(loaded, predict_matrix))
stopifnot(nrow(predicted) == length(samples) * nrow(clocks), !anyNA(predicted))
fwrite(predicted, file.path(out_dir, "predicted_ages.csv.gz"))
fwrite(clocks[, ..cols], file.path(out_dir, "applied_clocks.csv"))


reference <- rbindlist(lapply(loaded, `[[`, "testing"))[clocks[, .(task_id, clock_set, selected)], on = "task_id"]
reference <- reference[, .(age = age[1], all_clocks_median = median(predicted_age), best_clock = predicted_age[selected]),
                       by = .(clock_set, sample)]
fwrite(reference, file.path(out_dir, "reference_ages.csv"))

message("Predicted ages of ", length(samples), " samples (months) and share of features set to 0")
predicted[, clock := fifelse(task_id %in% clocks[selected == TRUE, task_id], "best clock", "other clocks")]
print(predicted[, .(median_age = median(predicted_age), low = min(predicted_age), high = max(predicted_age),
                    median_age_training_mean = median(predicted_age_training_mean), mean_filled = mean(filled_share),
                    high_filled = max(filled_share)), by = .(clock_set, clock)])
