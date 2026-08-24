# Reproduce the Dartmouth Facebook100 half of the paper from raw data.
#
# Usage from the project root:
#   Rscript analysis/00_run_all.R

source(file.path("R", "setup.R"))

paper_scripts <- file.path(
  "analysis",
  c(
    "01_prepare_network.R",
    "02_descriptive_analysis.R",
    "03_assortativity.R",
    "04_main_years_network.R",
    "05_community_analysis.R",
    "06_ergm_analysis.R"
  )
)

walk(paper_scripts, function(script) {
  message("\n--- Running ", script, " ---")
  sys.source(script, envir = .GlobalEnv)
})

message("\nAnalysis complete. See output/figures and output/tables.")
