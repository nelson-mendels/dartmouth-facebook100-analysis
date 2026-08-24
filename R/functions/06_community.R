# Louvain receives only network ties. Class year is joined after detection so
# the comparison measures whether structural communities align with cohorts.

analyze_community_year_alignment <- function(graph, seed = ANALYSIS_SEED) {
  set.seed(seed)
  communities <- cluster_louvain(graph)

  node_communities <- tibble(
    vertex_id = seq_len(vcount(graph)),
    community = membership(communities),
    year = as.character(vertex_attr(graph, "year"))
  )

  community_year_table <- node_communities |>
    count(community, year, name = "n") |>
    group_by(community) |>
    mutate(community_size = sum(n), share = n / community_size) |>
    arrange(community, desc(share)) |>
    ungroup()

  community_year_summary <- community_year_table |>
    group_by(community) |>
    slice_max(n, n = 1L, with_ties = FALSE) |>
    ungroup() |>
    transmute(
      community,
      community_size,
      dominant_year = year,
      dominant_year_count = n,
      dominant_year_share = share
    ) |>
    arrange(desc(community_size))

  overall_summary <- community_year_summary |>
    summarise(
      n_communities = n(),
      avg_dominant_year_share = mean(dominant_year_share),
      median_dominant_year_share = median(dominant_year_share),
      min_dominant_year_share = min(dominant_year_share),
      max_dominant_year_share = max(dominant_year_share)
    )

  list(
    communities = communities,
    node_communities = node_communities,
    community_year_table = community_year_table,
    community_year_summary = community_year_summary,
    overall_summary = overall_summary
  )
}

