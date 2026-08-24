# File-system helpers keep paths and error messages consistent across scripts.

require_file <- function(path, how_to_create = NULL) {
  if (!file.exists(path)) {
    message <- paste0("Required file not found: ", path)
    if (!is.null(how_to_create)) {
      message <- paste0(message, "\n", how_to_create)
    }
    stop(message, call. = FALSE)
  }
  invisible(path)
}

read_network_artifact <- function() {
  path <- file.path(PROCESSED_DIR, "dartmouth_clean_network.rds")
  require_file(path, "Run analysis/01_prepare_network.R first.")
  readRDS(path)
}

read_main_years_artifact <- function() {
  path <- file.path(PROCESSED_DIR, "dartmouth_main_years_graph.rds")
  require_file(path, "Run analysis/04_main_years_network.R first.")
  readRDS(path)
}

write_table <- function(data, filename) {
  readr::write_csv(data, file.path(TABLE_DIR, filename), na = "")
}

