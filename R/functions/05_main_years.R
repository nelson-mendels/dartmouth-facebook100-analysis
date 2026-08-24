# The main-years graph contains the four undergraduate cohorts present in the
# September 2005 snapshot. The largest connected component is retained, as in
# the paper, before visualization and community detection.

make_main_years_graph <- function(
    network_object,
    years_keep = MAIN_YEARS,
    keep_largest_component = TRUE) {
  graph <- network_object$graph
  years <- vertex_attr(graph, "year")
  graph <- induced_subgraph(graph, V(graph)[!is.na(years) & years %in% years_keep])

  if (keep_largest_component) {
    graph <- largest_component(graph)
  }
  graph
}

calculate_fr_layout <- function(graph, seed = ANALYSIS_SEED, iterations = 2500L) {
  set.seed(seed)
  layout_with_fr(graph, niter = iterations)
}

