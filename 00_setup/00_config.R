# Shared configuration sourced by every analysis notebook and script: paths,
# palette, figure theme, design keys and plotting helpers.

suppressPackageStartupMessages({
  library(here)
  library(dplyr)
  library(tidyr)
  library(readr)
  library(readxl)
  library(ggplot2)
  library(ggdist)
  library(ggpubr)
  library(patchwork)
})

# ---- Paths -------------------------------------------------------------------
dir_data    <- here("data")
dir_results <- here("results")
dir_tables  <- here("results", "tables")
dir_figs    <- here("07_final_manuscript_figures", "figures")
for (d in c(dir_results, dir_tables, dir_figs)) dir.create(d, showWarnings = FALSE, recursive = TRUE)

path_metadata      <- file.path(dir_data, "metadata", "final_metadata_uniqueID_new.xlsx")
path_tank_key      <- file.path(dir_data, "metadata", "tank_key.csv")
path_blood         <- file.path(dir_data, "phenotypes", "blood_rapamycin.csv")
path_ae_repro      <- file.path(dir_data, "phenotypes", "aged_reproduction.xlsx")
path_le_repro      <- file.path(dir_data, "phenotypes", "lifelong_reproduction.xlsx")
path_le_dissect    <- file.path(dir_data, "phenotypes", "lifelong_dissections.xlsx")
path_clock_pred    <- file.path(dir_data, "clock_outputs", "predicted_ages.csv.gz")
path_clocks        <- file.path(dir_data, "clock_outputs", "applied_clocks.csv")
path_reference     <- file.path(dir_data, "clock_outputs", "reference_ages.csv")
path_coverage      <- file.path(dir_data, "clock_outputs", "coverage_summary.csv")
path_loco_tracks   <- file.path(dir_data, "behaviour", "locomotion_track_metrics.csv")
path_loco_calib    <- file.path(dir_data, "behaviour", "locomotion_video_qc.csv")
path_ntdt_fish     <- file.path(dir_data, "behaviour", "ntdt_fish_metrics.csv")
path_ntdt_geom     <- file.path(dir_data, "behaviour", "ntdt_session_geometry.csv")
path_lab_speed_ae  <- file.path(dir_data, "behaviour", "lab_speed_aged.csv")
path_lab_speed_le  <- file.path(dir_data, "behaviour", "lab_speed_lifelong.csv")
path_lab_ntdt      <- file.path(dir_data, "behaviour", "lab_ntdt_lifelong.csv")

# Large inputs that are not part of the repository (collated idtracker.ai
# trajectories). Coverage files and clocks are set in hpc_config.sh.
dir_raw <- Sys.getenv("CH6_RAW_DIR", here("raw"))

stop_if_missing <- function(...) {
  paths <- c(...)
  miss <- paths[!file.exists(paths)]
  if (length(miss)) stop("Missing required input(s):\n", paste(miss, collapse = "\n"))
}

# ---- Design ------------------------------------------------------------------
treatment_levels <- c("Control", "Low", "High")
genotype_levels  <- c("WT", "msh2+/-")

recode_genotype <- function(x) {
  factor(dplyr::recode(x, ABWT = "WT", TUGMxABWT = "msh2+/-"), levels = genotype_levels)
}

load_tank_key <- function() {
  stop_if_missing(path_tank_key)
  read_csv(path_tank_key, show_col_types = FALSE) %>%
    mutate(Treatment = factor(Treatment, levels = treatment_levels),
           Genotype = factor(Genotype, levels = genotype_levels))
}

# ---- Palette -----------------------------------------------------------------
master_pal <- c(
  Control = "#D95F02", Low = "#17836A", High = "#7570B3",
  Female = "#F47DB8", Male = "#335C81",
  Cluster = "#4A8D8A", Point = "#D79A4A", Tile = "#C46E7A"
)

# ---- Theme -------------------------------------------------------------------
plot_theme <- theme_classic2(base_size = 16) +
  theme(
    axis.title   = element_text(size = 16, face = "bold"),
    axis.text    = element_text(size = 14, face = "bold"),
    strip.text   = element_text(size = 15, face = "bold"),
    legend.text  = element_text(size = 12, face = "bold"),
    strip.background = element_rect(fill = "gray95"),
    plot.title   = element_text(size = 16, face = "bold")
  )

# Half-violin with 50% and 95% intervals and a black point at the median.
halfeye <- function(...) {
  ggdist::stat_halfeye(
    adjust = 0.6, width = 0.6, .width = c(0.5, 0.95),
    justification = -0.15, point_colour = "black", alpha = 0.6, ...
  )
}

p_to_stars <- function(p) {
  dplyr::case_when(p < 0.001 ~ "***", p < 0.01 ~ "**", p < 0.05 ~ "*", TRUE ~ NA_character_)
}

# Significance brackets for model-based contrasts against Control. `contrasts`
# needs columns group2 (Low or High), p and any facet columns; brackets are
# drawn only for p < 0.05.
bracket_df <- function(contrasts, y_values, step = 0.08, start = 0.08) {
  rng <- range(y_values, na.rm = TRUE)
  span <- diff(rng); if (!is.finite(span) || span == 0) span <- 1
  contrasts %>%
    mutate(label = p_to_stars(p), group1 = "Control") %>%
    filter(!is.na(label)) %>%
    group_by(across(-any_of(c("group1", "group2", "p", "label", "estimate")))) %>%
    mutate(y.position = rng[2] + start * span + (row_number() - 1) * step * span) %>%
    ungroup()
}

add_brackets <- function(p, brackets, size = 5) {
  if (is.null(brackets) || nrow(brackets) == 0) return(p)
  p + ggpubr::stat_pvalue_manual(brackets, label = "label", tip.length = 0.01,
                                 size = size, inherit.aes = FALSE)
}

# Treatment distributions with one point per experimental unit and n labels.
treatment_halfeye <- function(df, y, ylab, facet = NULL, contrasts = NULL, units = NULL) {
  yr <- range(df[[y]], na.rm = TRUE)
  by <- c("Treatment", facet)
  nl <- df %>% count(across(all_of(by)), name = "n") %>%
    mutate(yy = yr[2] + 0.30 * diff(yr), label = paste0("n = ", n))
  p <- ggplot(df, aes(Treatment, .data[[y]], colour = Treatment, fill = Treatment)) +
    halfeye() +
    geom_point(position = position_nudge(x = -0.1), size = 1.6, alpha = 0.6, shape = 16) +
    geom_text(data = nl, aes(Treatment, yy, label = label), inherit.aes = FALSE,
              size = 3.4, fontface = "bold") +
    scale_colour_manual(values = master_pal, guide = "none") +
    scale_fill_manual(values = master_pal, guide = "none") +
    labs(x = NULL, y = ylab) +
    plot_theme
  if (!is.null(facet)) p <- p + facet_wrap(facet, nrow = 1)
  if (!is.null(contrasts)) p <- add_brackets(p, bracket_df(contrasts, df[[y]]))
  p
}

# Writes <path>.pdf, with Cairo when R has it, and <path>.png where R can draw one. The PNG is skipped with a message
# otherwise, and a PNG of an earlier run is removed so that it cannot be taken for the current figure.
write_plot <- function(plot, path, width, height, dpi = 400) {
  ggsave(paste0(path, ".pdf"), plot, width = width, height = height, bg = "white",
         device = if (capabilities("cairo")) cairo_pdf else grDevices::pdf)
  unlink(paste0(path, ".png"))
  tryCatch(suppressWarnings(ggsave(paste0(path, ".png"), plot, width = width, height = height, dpi = dpi, bg = "white")),
           error = function(e) message("No PNG for ", basename(path), ": ", conditionMessage(e)))
}

save_fig <- function(plot, name, width, height, dpi = 400) {
  write_plot(plot, file.path(dir_results, name), width, height, dpi)
  saveRDS(plot, file.path(dir_results, paste0(name, ".rds")))
  invisible(plot)
}

write_table <- function(x, name) {
  write_csv(x, file.path(dir_tables, paste0(name, ".csv")))
  invisible(x)
}

# Likelihood-ratio tests for a two-factor model with interaction: the
# interaction against the additive model, then each main effect against the
# additive model without it.
lrt_table <- function(full, outcome, data, f1 = "Treatment", f2 = "Genotype") {
  int <- paste0(f1, ":", f2)
  full <- update(full, data = data)
  no_int <- update(full, as.formula(paste(". ~ . -", int)), data = data)
  no_1 <- update(no_int, as.formula(paste(". ~ . -", f1)), data = data)
  no_2 <- update(no_int, as.formula(paste(". ~ . -", f2)), data = data)
  row <- function(a, b, term) {
    t <- as.data.frame(anova(a, b))
    df_col <- if ("Chi Df" %in% names(t)) "Chi Df" else "Df"
    tibble(term = term, chisq = t$Chisq[2], df = t[[df_col]][2], p = t[["Pr(>Chisq)"]][2])
  }
  bind_rows(row(no_int, full, paste(f1, "x", f2)), row(no_1, no_int, f1), row(no_2, no_int, f2)) %>%
    mutate(outcome = outcome, .before = 1)
}

fmt_p <- function(p) ifelse(p < 0.0001, "< 0.0001", formatC(p, format = "fg", digits = 2))
