# Functions for reading the Facebook100 MATLAB format and constructing the
# cleaned Dartmouth student network used throughout the paper.

facebook100_attribute_names <- c(
  "status", "gender", "major", "second_major", "residence", "year",
  "high_school"
)

read_facebook100_mat <- function(file_path) {
  require_file(file_path)
  mat_data <- R.matlab::readMat(file_path)

  if (!all(c("A", "local.info") %in% names(mat_data))) {
    stop("The MATLAB file must contain A and local_info objects.", call. = FALSE)
  }

  adjacency <- mat_data$A
  local_info <- as_tibble(mat_data$local.info, .name_repair = "minimal")

  if (ncol(local_info) != length(facebook100_attribute_names)) {
    stop("Unexpected number of columns in local_info.", call. = FALSE)
  }
  if (nrow(local_info) != nrow(adjacency)) {
    stop("The adjacency matrix and local_info have different node counts.", call. = FALSE)
  }

  names(local_info) <- facebook100_attribute_names
  nodes <- local_info |>
    mutate(
      node_id = row_number(),
      across(all_of(facebook100_attribute_names), ~ na_if(as.integer(.x), 0L))
    ) |>
    select(node_id, all_of(facebook100_attribute_names))

  graph <- graph_from_adjacency_matrix(
    adjacency,
    mode = "undirected",
    diag = FALSE
  )

  for (attribute in names(nodes)) {
    graph <- set_vertex_attr(graph, attribute, value = nodes[[attribute]])
  }

  list(graph = graph, nodes = nodes)
}

largest_component <- function(graph) {
  component_data <- components(graph)
  component_id <- which.max(component_data$csize)
  induced_subgraph(graph, V(graph)[component_data$membership == component_id])
}

network_node_table <- function(graph) {
  tibble(
    vertex_id = seq_len(vcount(graph)),
    node_id = vertex_attr(graph, "node_id"),
    status = vertex_attr(graph, "status"),
    gender = vertex_attr(graph, "gender"),
    major = vertex_attr(graph, "major"),
    second_major = vertex_attr(graph, "second_major"),
    residence = vertex_attr(graph, "residence"),
    year = vertex_attr(graph, "year"),
    high_school = vertex_attr(graph, "high_school")
  )
}

clean_dartmouth_network <- function(file_path) {
  raw <- read_facebook100_mat(file_path)
  graph <- raw$graph

  # Facebook100 status code 1 denotes students. Missing status codes are not
  # treated as students because the paper studies student social structure.
  student_vertices <- V(graph)[
    !is.na(vertex_attr(graph, "status")) & vertex_attr(graph, "status") == 1L
  ]
  student_graph <- induced_subgraph(graph, student_vertices)
  clean_graph <- largest_component(student_graph)

  list(
    graph = clean_graph,
    nodes = network_node_table(clean_graph),
    school = "Dartmouth"
  )
}

summarize_cleaning_steps <- function(file_path) {
  raw <- read_facebook100_mat(file_path)
  original_graph <- raw$graph
  student_graph <- induced_subgraph(
    original_graph,
    V(original_graph)[
      !is.na(vertex_attr(original_graph, "status")) &
        vertex_attr(original_graph, "status") == 1L
    ]
  )
  clean_graph <- largest_component(student_graph)

  tibble(
    step = c(
      "Original Dartmouth Facebook network",
      "Student-only network",
      "Student-only largest connected component"
    ),
    nodes = c(vcount(original_graph), vcount(student_graph), vcount(clean_graph)),
    edges = c(ecount(original_graph), ecount(student_graph), ecount(clean_graph))
  ) |>
    mutate(
      nodes_removed_from_previous = lag(nodes) - nodes,
      edges_removed_from_previous = lag(edges) - edges,
      pct_nodes_kept_from_original = nodes / first(nodes),
      pct_edges_kept_from_original = edges / first(edges)
    )
}

