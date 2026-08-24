# Shared setup for every analysis script.
#
# Run scripts from the R project root. RStudio does this automatically when
# DartmouthFacebook100.Rproj is open; command-line examples in the README also
# start from that directory.

required_packages <- c(
  "dplyr", "ergm", "forcats", "ggplot2", "igraph", "intergraph",
  "network", "purrr", "R.matlab", "readr", "scales", "stringr",
  "tibble", "tidyr"
)

missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]

if (length(missing_packages) > 0L) {
  stop(
    "Install the missing packages before running the analysis: ",
    paste(missing_packages, collapse = ", "),
    call. = FALSE
  )
}

suppressPackageStartupMessages({
  library(dplyr)
  library(forcats)
  library(ggplot2)
  library(igraph)
  library(purrr)
  library(readr)
  library(stringr)
  library(tibble)
  library(tidyr)
})

if (!file.exists("DartmouthFacebook100.Rproj")) {
  stop(
    "Run this script from the DartmouthFacebook100 project root.",
    call. = FALSE
  )
}

DATA_PATH <- file.path("data", "raw", "Dartmouth6.mat")
PROCESSED_DIR <- file.path("data", "processed")
FIGURE_DIR <- file.path("output", "figures")
TABLE_DIR <- file.path("output", "tables")
MAIN_YEARS <- 2006:2009
ANALYSIS_SEED <- 123L

walk(
  c(PROCESSED_DIR, FIGURE_DIR, TABLE_DIR),
  dir.create,
  recursive = TRUE,
  showWarnings = FALSE
)

function_files <- sort(list.files(
  file.path("R", "functions"),
  pattern = "[.]R$",
  full.names = TRUE
))
walk(function_files, source, local = .GlobalEnv)
