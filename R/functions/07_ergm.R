# Separate within-year ERGMs hold class year constant by construction. Models
# include residence, major, and gender nodematch terms; high school is omitted
# because shared-high-school dyads are too sparse within individual cohorts.

fit_within_year_ergm <- function(
    network_object,
    year_value,
    required_attributes = c("residence", "major", "gender"),
    keep_largest_component = TRUE,
    seed = ANALYSIS_SEED) {
  set.seed(seed)
  graph <- network_object$graph
  keep <- !is.na(vertex_attr(graph, "year")) &
    vertex_attr(graph, "year") == year_value

  for (attribute in required_attributes) {
    keep <- keep & !is.na(vertex_attr(graph, attribute))
  }

  graph <- induced_subgraph(graph, V(graph)[keep])
  if (keep_largest_component) {
    graph <- largest_component(graph)
  }
  if (vcount(graph) < 50L) {
    stop("Too few eligible students for class year ", year_value, call. = FALSE)
  }

  # Character attributes are preserved as categorical vertex attributes by
  # intergraph when the igraph object is converted to a network object.
  for (attribute in c(required_attributes, "year")) {
    graph <- set_vertex_attr(
      graph,
      attribute,
      value = as.character(vertex_attr(graph, attribute))
    )
  }

  network_graph <- intergraph::asNetwork(graph)
  model <- ergm::ergm(
    network_graph ~ edges +
      nodematch("residence") +
      nodematch("major") +
      nodematch("gender"),
    control = ergm::control.ergm(
      MCMC.samplesize = 10000,
      MCMLE.maxit = 30
    )
  )

  coefficients <- summary(model)$coefficients
  results <- tibble(
    year = year_value,
    nodes = vcount(graph),
    edges = ecount(graph),
    density = edge_density(graph, loops = FALSE),
    term = rownames(coefficients),
    estimate = coefficients[, "Estimate"],
    std_error = coefficients[, "Std. Error"],
    p_value = coefficients[, "Pr(>|z|)"],
    odds_ratio = exp(estimate)
  )

  list(graph = graph, model = model, results = results)
}

fit_all_within_year_ergms <- function(
    network_object,
    years = MAIN_YEARS,
    seed = ANALYSIS_SEED) {
  models <- set_names(vector("list", length(years)), as.character(years))

  for (year_value in years) {
    message("Fitting within-year ERGM for class of ", year_value, " ...")
    models[[as.character(year_value)]] <- fit_within_year_ergm(
      network_object,
      year_value,
      seed = seed
    )
  }
  models
}

tidy_ergm_results <- function(model_objects) {
  map_dfr(model_objects, "results")
}

format_ergm_table <- function(results) {
  results |>
    filter(term != "edges") |>
    mutate(
      term = str_remove(term, "nodematch[.]") |> str_to_title(),
      conf_low = exp(estimate - 1.96 * std_error),
      conf_high = exp(estimate + 1.96 * std_error),
      stars = case_when(
        p_value < 0.001 ~ "***",
        p_value < 0.01 ~ "**",
        p_value < 0.05 ~ "*",
        TRUE ~ ""
      ),
      p_label = if_else(p_value < 0.001, "<0.001", sprintf("%.3f", p_value)),
      or_ci_label = paste0(
        sprintf("%.2f", odds_ratio), stars, " [",
        sprintf("%.2f", conf_low), ", ", sprintf("%.2f", conf_high), "]"
      )
    ) |>
    select(
      year, nodes, edges, density, term, estimate, std_error, odds_ratio,
      conf_low, conf_high, p_value, p_label, stars, or_ci_label
    ) |>
    arrange(year, term)
}

make_ergm_paper_table <- function(formatted_results) {
  formatted_results |>
    select(year, term, or_ci_label) |>
    pivot_wider(names_from = term, values_from = or_ci_label) |>
    select(
      `Class year` = year,
      `Same residence` = Residence,
      `Same major` = Major,
      `Same gender` = Gender
    )
}

