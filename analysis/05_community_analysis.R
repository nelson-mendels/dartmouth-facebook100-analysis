# Reproduce paper Figure 3: Louvain communities detected from ties alone and
# then compared with class-year labels.

source(file.path("R", "setup.R"))
main_years_graph <- read_main_years_artifact()

community_result <- analyze_community_year_alignment(main_years_graph)
community_plot <- make_community_heatmap(community_result$community_year_table)

write_table(community_result$community_year_table, "community_year_composition.csv")
write_table(community_result$community_year_summary, "community_year_summary.csv")
write_table(community_result$overall_summary, "community_alignment_summary.csv")

ggsave(
  file.path(FIGURE_DIR, "figure_03_community_year_heatmap.png"),
  community_plot,
  width = 9,
  height = 5.5,
  dpi = 300,
  bg = "white"
)

message("Reproduced paper Figure 3 and community tables.")
