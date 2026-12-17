# Per-track locomotor metrics from the collated idtracker.ai trajectories of the
# group swimming assays (aged and lifelong experiments).
# Inputs:  <CH6_RAW_DIR>/Aged_Locomotion_all_trajectories.csv,
#          <CH6_RAW_DIR>/Lifelong_Locomotion_all_trajectories.csv
# Outputs: data/behaviour/locomotion_track_metrics.csv (one row per identity x video)
#          data/behaviour/locomotion_video_qc.csv (one row per video)
# Usage:   CH6_RAW_DIR=/path/to/trajectories Rscript 04_locomotion/01_extract_locomotion_metrics.R

source(here::here("00_setup", "00_config.R"))
suppressPackageStartupMessages(library(data.table))

raw_files <- file.path(dir_raw, c("Aged_Locomotion_all_trajectories.csv",
                                  "Lifelong_Locomotion_all_trajectories.csv"))
stop_if_missing(raw_files)

bin_hz         <- 10     # positions are reduced to the median of each 0.1 s bin
arena_diam_mm  <- 235
max_speed_mm_s <- 600    # 10 Hz steps faster than this are tracking errors
move_mm_s      <- 10     # speed above which a fish counts as moving
turn_min_mm_s  <- 20     # turning rate is computed only on steps faster than this
wall_zone_mm   <- 20     # thigmotaxis zone width
window_s       <- c(60, 1260)  # minutes 1-21 of the recording
lab_windows    <- list(min_2_6 = c(120, 360), min_16_21 = c(960, 1260))

# GoPro splits a recording into chapters (m1, m2, ...); chapter start times are
# the summed durations of the preceding chapters. A missing first chapter is
# given the modal chapter length of that frame rate.
chapter_offsets <- function(v) {
  v <- v[order(chapter)]
  full_len <- v[, .(len = as.numeric(names(which.max(table(round(dur_s)))))), by = fps]
  v[, offset := 0]
  for (i in seq_len(nrow(v))) {
    k <- as.integer(sub("m", "", v$chapter[i]))
    prev <- v[as.integer(sub("m", "", chapter)) < k]
    missing_prev <- (k - 1) - nrow(prev)
    v$offset[i] <- sum(prev$dur_s) + missing_prev * full_len[fps == v$fps[i], len]
  }
  v
}

track_metrics <- function(x, y, t, px_per_mm, cx, cy, r_mm) {
  ok <- !is.na(x)
  if (sum(ok) < 10) return(NULL)
  b <- data.table(bin = floor(t[ok] * bin_hz), x = x[ok], y = y[ok])
  b <- b[, .(x = median(x), y = median(y)), by = bin]
  full <- data.table(bin = seq(min(b$bin), max(b$bin)))
  b <- b[full, on = "bin"]
  b[, t := bin / bin_hz]
  step <- sqrt(diff(b$x)^2 + diff(b$y)^2) / px_per_mm
  speed <- step * bin_hz
  jump <- !is.na(speed) & speed > max_speed_mm_s
  speed[jump] <- NA
  heading <- atan2(diff(b$y), diff(b$x))
  turn <- abs((diff(heading) + pi) %% (2 * pi) - pi) * 180 / pi * bin_hz
  fast <- head(speed, -1) > turn_min_mm_s & tail(speed, -1) > turn_min_mm_s
  wall_mm <- r_mm - sqrt((b$x - cx)^2 + (b$y - cy)^2) / px_per_mm
  t_step <- head(b$t, -1)
  in_win <- function(w) t_step >= w[1] & t_step < w[2]
  m <- in_win(window_s)
  out <- data.table(
    valid_s          = sum(!is.na(speed[m])) / bin_hz,
    jump_frac        = mean(jump[m & !is.na(step)]),
    mean_speed_mm_s  = mean(speed[m], na.rm = TRUE),
    time_moving_pct  = 100 * mean(speed[m] > move_mm_s, na.rm = TRUE),
    peak_speed_mm_s  = unname(quantile(speed[m], 0.95, na.rm = TRUE)),
    thigmotaxis_pct  = 100 * mean(wall_mm[b$t >= window_s[1] & b$t < window_s[2]] < wall_zone_mm, na.rm = TRUE),
    turn_rate_deg_s  = mean(turn[head(m, -1) & fast], na.rm = TRUE)
  )
  for (nm in names(lab_windows)) {
    w <- in_win(lab_windows[[nm]])
    out[[paste0("mean_speed_", nm)]] <- if (sum(!is.na(speed[w])) > 0) mean(speed[w], na.rm = TRUE) else NA_real_
  }
  out
}

process_experiment <- function(path) {
  message("Reading ", basename(path))
  d <- fread(path, drop = 1, showProgress = FALSE)
  xcols <- grep("^x[0-9]+$", names(d), value = TRUE)
  d[, session := basename(dirname(dirname(dirname(File))))]
  d[, chapter := tolower(sub(".*\\.([Mm][0-9]+)$", "\\1", session))]
  d[, video_id := sub("^session_", "", session)]

  vids <- d[, .(Experiment = Experiment[1], Tank = Tank[1], Timepoint = Timepoint[1],
                chapter = chapter[1], fps = round((.N - 1) / (max(time) - min(time))),
                dur_s = max(time)), by = video_id]
  vids <- vids[, chapter_offsets(.SD), by = .(Experiment, Tank, Timepoint)]

  # Arena calibration per tank x timepoint from the pooled positions of all
  # fish, using every 10th frame.
  ycols <- sub("x", "y", xcols)
  sub10 <- d[seq(1, .N, by = 10), c("Tank", "Timepoint", xcols, ycols), with = FALSE]
  calib <- sub10[, {
    x <- unlist(.SD[, xcols, with = FALSE]); y <- unlist(.SD[, ycols, with = FALSE])
    .(x_lo = quantile(x, 0.001, na.rm = TRUE), x_hi = quantile(x, 0.999, na.rm = TRUE),
      y_lo = quantile(y, 0.001, na.rm = TRUE), y_hi = quantile(y, 0.999, na.rm = TRUE))
  }, by = .(Tank, Timepoint)]
  rm(sub10); gc()
  calib[, `:=`(cx = (x_lo + x_hi) / 2, cy = (y_lo + y_hi) / 2,
               px_per_mm = ((x_hi - x_lo) + (y_hi - y_lo)) / 2 / arena_diam_mm,
               aspect = (x_hi - x_lo) / (y_hi - y_lo))]
  vids <- calib[vids, on = .(Tank, Timepoint)]

  setkey(d, video_id)
  res <- vector("list", nrow(vids))
  for (i in seq_len(nrow(vids))) {
    v <- vids[i]
    dv <- d[.(v$video_id)]
    t <- dv$time + v$offset
    res[[i]] <- rbindlist(lapply(seq_along(xcols), function(j) {
      m <- track_metrics(dv[[xcols[j]]], dv[[sub("x", "y", xcols[j])]], t,
                         v$px_per_mm, v$cx, v$cy, arena_diam_mm / 2)
      if (is.null(m)) return(NULL)
      cbind(data.table(video_id = v$video_id, identity = j), m)
    }))
  }
  list(tracks = rbindlist(res), videos = vids)
}

out <- lapply(raw_files, process_experiment)
tracks <- rbindlist(lapply(out, `[[`, "tracks"))
videos <- rbindlist(lapply(out, `[[`, "videos"), fill = TRUE)
tracks <- videos[, .(video_id, Experiment, Tank, Timepoint, chapter, fps)][tracks, on = "video_id"]

fwrite(tracks, path_loco_tracks)
fwrite(videos, path_loco_calib)
message("Wrote ", nrow(tracks), " tracks from ", nrow(videos), " videos")
