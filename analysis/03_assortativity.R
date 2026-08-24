# Reproduce paper Figure 1: nominal assortativity by student attribute in the
# full cleaned student network.

source(file.path("R", "setup.R"))
dartmouth <- read_network_artifact()

assortativity_summary <- summarize_assortativity(dartmouth)
assortativity_plot <- make_assortativity_plot(assortativity_summary)

write_table(assortativity_summary, "assortativity.csv")
ggsave(
  file.path(FIGURE_DIR, "figure_01_assortativity.png"),
  assortativity_plot,
  width = 8,
  height = 5.5,
  dpi = 300,
  bg = "white"
)

message("Reproduced paper Figure 1 and its source table.")

