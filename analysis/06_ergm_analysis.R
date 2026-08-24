# Reproduce paper Table 5 using one ERGM for each main class year. Class year
# is held constant by fitting models to separate cohort subgraphs.

source(file.path("R", "setup.R"))
dartmouth <- read_network_artifact()

ergm_models <- fit_all_within_year_ergms(dartmouth)
ergm_results <- tidy_ergm_results(ergm_models)
ergm_formatted <- format_ergm_table(ergm_results)
paper_table_5 <- make_ergm_paper_table(ergm_formatted)

write_table(ergm_results, "within_year_ergm_coefficients.csv")
write_table(ergm_formatted, "within_year_ergm_odds_ratios.csv")
write_table(paper_table_5, "paper_table_5_ergm_odds_ratios.csv")

message("Reproduced paper Table 5.")
