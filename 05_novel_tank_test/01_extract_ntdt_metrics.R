# Per-fish metrics from the collated idtracker.ai trajectories of the novel
# tank diving test (side view, one fish per video).
# Input:   <CH6_RAW_DIR>/Novel_Tank_Diving_Test_all_trajectories.csv
# Outputs: data/behaviour/ntdt_fish_metrics.csv (one row per video)
#          data/behaviour/ntdt_session_geometry.csv (tank position per session)
# Usage:   CH6_RAW_DIR=/path/to/trajectories Rscript 05_novel_tank_test/01_extract_ntdt_metrics.R

source(here::here("00_setup", "00_config.R"))
suppressPackageStartupMessages(library(data.table))

raw_file <- file.path(dir_raw, "Novel_Tank_Diving_Test_all_trajectories.csv")
stop_if_missing(raw_file)

bin_hz          <- 10     # positions are reduced to the median of each 0.1 s bin
tank_length_mm  <- 420
max_speed_mm_s  <- 600    # 10 Hz steps faster than this are tracking errors
freeze_mm_s     <- 5      # speed below which a fish counts as immobile
freeze_min_s    <- 2      # immobility must last at least this long to count as freezing
assay_s         <- c(0, 360)
acclimation_s   <- 60
min_valid_frac  <- 0.75   # videos with fewer valid 0.1 s bins in minutes 1-6 are excluded

d <- fread(raw_file, select = c("File", "Timepoint", "Tank", "Fish", "time",
                                "trajectories1", "trajectories2"), showProgress = FALSE)
setnames(d, c("trajectories1", "trajectories2"), c("x", "y"))
d[, video_id := sub("^session_", "", basename(dirname(dirname(dirname(File)))))]
d[, File := NULL]

# Tank position per session (camera fixed within a session): surface and bottom
# from the pooled vertical extent of all fish, scale from the tank length.
geom <- d[!is.na(x), .(x_lo = quantile(x, 0.001), x_hi = quantile(x, 0.999),
                       y_top = quantile(y, 0.001), y_bottom = quantile(y, 0.999)), by = Timepoint]
geom[, `:=`(px_per_mm = (x_hi - x_lo) / tank_length_mm, y_mid = (y_top + y_bottom) / 2)]
fwrite(geom, path_ntdt_geom)
d <- geom[d, on = "Timepoint"]

fish_metrics <- function(v) {
  ok <- !is.na(v$x) & v$time < assay_s[2]
  fps <- round((nrow(v) - 1) / (max(v$time) - min(v$time)))
  base <- data.table(fps = fps, video_s = max(v$time))
  if (sum(ok) < 10) return(cbind(base, valid_frac = 0))
  b <- v[ok, .(x = median(x), y = median(y)), by = .(bin = floor(time * bin_hz))]
  b <- b[data.table(bin = seq(0, assay_s[2] * bin_hz - 1)), on = "bin"]
  b[, t := bin / bin_hz]
  ppm <- v$px_per_mm[1]
  speed <- c(NA, sqrt(diff(b$x)^2 + diff(b$y)^2) / ppm * bin_hz)
  speed[!is.na(speed) & speed > max_speed_mm_s] <- NA
  b[, speed := speed]
  b[, top := y < v$y_mid[1]]
  still <- !is.na(b$speed) & b$speed < freeze_mm_s
  r <- rle(still)
  freeze <- rep(r$values & r$lengths >= freeze_min_s * bin_hz, r$lengths)
  post <- b$t >= acclimation_s
  first_top <- b[top == TRUE, suppressWarnings(min(t))]
  cbind(base, data.table(
    valid_frac        = mean(!is.na(b$speed[post])),
    top_half_pct      = 100 * mean(b$top[post], na.rm = TRUE),
    freezing_pct      = 100 * mean(freeze[post & !is.na(b$speed)]),
    mean_speed_mm_s   = mean(b$speed[post], na.rm = TRUE),
    latency_top_s     = ifelse(is.finite(first_top), first_top, assay_s[2]),
    top_half_pct_0_6  = 100 * mean(b$top, na.rm = TRUE),
    freezing_pct_0_1  = 100 * mean(freeze[!post & !is.na(b$speed)])
  ))
}

res <- d[, fish_metrics(.SD), by = .(video_id, Timepoint, Tank, Fish)]
res[, Age := c(T1 = 9, T2 = 15, T3 = 20)[Timepoint]]
# 20-month videos number fish 1-5; the lab sheets number the same fish 2, 4, ..., 10.
res[, fish_lab := fifelse(Age == 20, Fish * 2L, as.integer(Fish))]
res[, rerun := grepl("rerun", video_id, ignore.case = TRUE)]
res[, include := valid_frac >= min_valid_frac]
# A fish filmed twice keeps the recording with more valid data.
res[, dup_rank := frank(-valid_frac, ties.method = "first"), by = .(Timepoint, Tank, Fish)]
res[dup_rank > 1, include := FALSE]
res[, dup_rank := NULL]

fwrite(res, path_ntdt_fish)
message("Wrote ", nrow(res), " videos; ", sum(res$include), " pass QC")
