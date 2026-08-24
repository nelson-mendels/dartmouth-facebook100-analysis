# Reproduce paper Figure 2: the force-directed graph of the four main
# undergraduate class years. The cached layout makes later reruns identical.

source(file.path("R", "setup.R"))
dartmouth <- read_network_artifact()

main_years_graph <- make_main_years_graph(dartmouth)
layout_path <- file.path(PROCESSED_DIR, "dartmouth_main_years_layout.rds")

if (file.exists(layout_path)) {
  main_years_layout <- readRDS(layout_path)
  if (nrow(main_years_layout) != vcount(main_years_graph)) {
    message("Cached layout has the wrong size; recalculating it.")
    main_years_layout <- calculate_fr_layout(main_years_graph)
  }
} else {
  message("Calculating the force-directed layout; this is the slowest figure step.")
  main_years_layout <- calculate_fr_layout(main_years_graph)
}

saveRDS(main_years_graph, file.path(PROCESSED_DIR, "dartmouth_main_years_graph.rds"))
saveRDS(main_years_layout, layout_path)

main_years_summary <- tibble(
  nodes = vcount(main_years_graph),
  edges = ecount(main_years_graph),
  components = components(main_years_graph)$no
)
main_year_counts <- tibble(year = vertex_attr(main_years_graph, "year")) |>
  count(year, name = "nodes")

write_table(main_years_summary, "main_years_network_summary.csv")
write_table(main_year_counts, "main_years_class_counts.csv")
save_main_years_network_plot(
  main_years_graph,
  main_years_layout,
  file.path(FIGURE_DIR, "figure_02_main_years_network.png")
)

message("Reproduced paper Figure 2.")

