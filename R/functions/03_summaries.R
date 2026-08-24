# Descriptive summaries reported for the cleaned Dartmouth network.

paper_attributes <- c("year", "gender", "high_school", "major", "residence")

attribute_labels <- c(
  year = "Class year",
  gender = "Gender",
  high_school = "High school",
  major = "Major",
  residence = "Residence"
)

summarize_network <- function(network_object) {
  graph <- network_object$graph
  node_degree <- degree(graph)

  tibble(
    school = network_object$school,
    nodes = vcount(graph),
    edges = ecount(graph),
    density = edge_density(graph, loops = FALSE),
    avg_degree = mean(node_degree),
    median_degree = median(node_degree),
    max_degree = max(node_degree),
    transitivity = transitivity(graph, type = "global"),
    degree_centralization = centr_degree(graph, normalized = TRUE)$centralization
  )
}

summarize_missingness <- function(network_object) {
  graph <- network_object$graph

  map_dfr(paper_attributes, function(attribute) {
    values <- vertex_attr(graph, attribute)
    tibble(
      attribute = attribute,
      nodes = vcount(graph),
      non_missing = sum(!is.na(values)),
      missing = sum(is.na(values)),
      pct_non_missing = mean(!is.na(values)),
      n_categories = n_distinct(values, na.rm = TRUE)
    )
  })
}

summarize_class_years <- function(network_object, main_years = MAIN_YEARS) {
  tibble(year = vertex_attr(network_object$graph, "year")) |>
    mutate(year = if_else(is.na(year), "Missing", as.character(year))) |>
    count(year, name = "nodes") |>
    mutate(
      share = nodes / sum(nodes),
      main_undergraduate_year = year %in% as.character(main_years)
    ) |>
    arrange(desc(nodes))
}

