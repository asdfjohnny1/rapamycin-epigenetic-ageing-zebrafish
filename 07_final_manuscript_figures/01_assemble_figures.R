# Assembles the main and supplementary manuscript figures from the panel
# objects saved by stages 01-06 (results/panel_*.rds) and writes them to
# 07_final_manuscript_figures/figures/.

source(here::here("00_setup", "00_config.R"))

panel <- function(name) {
  path <- file.path(dir_results, paste0(name, ".rds"))
  stop_if_missing(path)
  readRDS(path)
}

write_figure <- function(plot, name, width, height) {
  write_plot(plot, file.path(dir_figs, name), width, height)
  message("Saved ", name)
}

tag <- function(p, collect = FALSE) {
  if (collect) p <- p + plot_layout(guides = "collect")
  p + plot_annotation(tag_levels = "A") &
    theme(plot.tag = element_text(size = 20, face = "bold"))
}

# ---- Main figures ------------------------------------------------------------
fig1 <- (panel("panel_blood_concentration") | panel("panel_aged_spawning")) +
  plot_layout(widths = c(0.55, 1))
write_figure(tag(fig1), "Figure_1_exposure_and_reproduction", 11, 7)

# One version per clock set
for (set in c("multitissue", "longitudinal")) {
  p <- function(name) panel(paste0(name, "_", set))
  fig2 <- (p("panel_epigenetic_treatment_all_clocks") | p("panel_epigenetic_treatment_best_clock")) /
    (p("panel_clock_validity") | p("panel_per_clock_effects"))
  write_figure(tag(fig2), paste0("Figure_2_epigenetic_age_", set), 13, 11)
}

fig3 <- panel("panel_tumours")
write_figure(fig3, "Figure_3_ovarian_tumours", 7, 7)

fig4 <- (panel("panel_locomotion_aged") / panel("panel_locomotion_lifelong") / panel("panel_ntdt_top_half")) +
  plot_layout(heights = c(0.8, 1.3, 1))
write_figure(tag(fig4), "Figure_4_behaviour", 14, 17)

# ---- Supplementary figures ---------------------------------------------------
supp1 <- (panel("panel_locomotion_lab_agreement") | panel("panel_ntdt_tracking_qc")) +
  plot_layout(widths = c(1, 0.8))
write_figure(tag(supp1), "Supplementary_Figure_1_tracking_validation", 10, 5.8)

supp2 <- (panel("panel_lifelong_spawning") | panel("panel_lifelong_embryos")) / panel("panel_body_weight")
write_figure(tag(supp2), "Supplementary_Figure_2_lifelong_reproduction_and_size", 12, 10)

supp3 <- panel("panel_ntdt_freezing")
write_figure(supp3, "Supplementary_Figure_3_ntdt_freezing", 6.5, 5.5)

for (set in c("multitissue", "longitudinal")) {
  supp4 <- (panel(paste0("panel_effect_by_clock_error_", set)) / panel(paste0("panel_effect_by_design_", set))) +
    plot_layout(heights = c(1, 1.8))
  write_figure(tag(supp4), paste0("Supplementary_Figure_4_epigenetic_effect_by_clock_", set), 11, 14)
}

write_figure(panel("panel_clock_validity"), "Supplementary_Figure_5_clock_validity", 10, 9)
