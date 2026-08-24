# Produce descriptive statistics, paper Table 1 data, and two diagnostic
# figures describing attribute coverage and class-year composition.

source(file.path("R", "setup.R"))
dartmouth <- read_network_artifact()

network_summary <- summarize_network(dartmouth)
missingness <- summarize_missingness(dartmouth)
year_counts <- summarize_class_years(dartmouth)

paper_table_1 <- missingness |>
  mutate(
    Attribute = recode(attribute, !!!attribute_labels),
    `Non-missing share` = scales::percent(pct_non_missing, accuracy = 0.1),
    `Number of categories` = n_categories
  ) |>
  select(Attribute, `Non-missing share`, `Number of categories`)

write_table(network_summary, "network_summary.csv")
write_table(missingness, "attribute_missingness.csv")
write_table(paper_table_1, "paper_table_1_attribute_coverage.csv")
write_table(year_counts, "class_year_counts.csv")

coverage_plot <- make_attribute_coverage_plot(missingness)
year_composition_plot <- make_year_composition_plot(year_counts)

ggsave(
  file.path(FIGURE_DIR, "attribute_coverage.png"),
  coverage_plot,
  width = 9,
  height = 5.5,
  dpi = 300,
  bg = "white"
)
ggsave(
  file.path(FIGURE_DIR, "class_year_composition.png"),
  year_composition_plot,
  width = 10,
  height = 6,
  dpi = 300,
  bg = "white"
)

message("Wrote descriptive tables and figures.")

