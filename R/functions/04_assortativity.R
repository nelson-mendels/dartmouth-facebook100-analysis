# Nominal assortativity is calculated on the induced subgraph of nodes with a
# reported value for the attribute. This matches the original analysis and
# avoids treating missing values as a substantive category.

calculate_nominal_assortativity <- function(graph, attribute) {
  values <- vertex_attr(graph, attribute)
  observed_vertices <- V(graph)[!is.na(values)]

  if (length(observed_vertices) < 2L) {
    return(NA_real_)
  }

  observed_graph <- induced_subgraph(graph, observed_vertices)
  observed_values <- vertex_attr(observed_graph, attribute)
  if (n_distinct(observed_values) < 2L) {
    return(NA_real_)
  }

  assortativity_nominal(
    observed_graph,
    as.integer(factor(observed_values)),
    directed = FALSE
  )
}

summarize_assortativity <- function(network_object) {
  graph <- network_object$graph

  tibble(
    school = network_object$school,
    year_assort = calculate_nominal_assortativity(graph, "year"),
    residence_assort = calculate_nominal_assortativity(graph, "residence"),
    major_assort = calculate_nominal_assortativity(graph, "major"),
    high_school_assort = calculate_nominal_assortativity(graph, "high_school"),
    gender_assort = calculate_nominal_assortativity(graph, "gender")
  )
}

