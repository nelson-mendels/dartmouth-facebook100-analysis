# Publication figures use the same palette and labels as the final monolithic
# script. File-writing functions receive explicit paths so every output is
# deterministic and easy to locate.

year_palette <- c(
  `2006` = "#1b9e77",
  `2007` = "#d95f02",
  `2008` = "#7570b3",
  `2009` = "#e7298a"
)

make_attribute_coverage_plot <- function(missingness) {
  plot_data <- missingness |>
    mutate(
      attribute_label = recode(attribute, !!!attribute_labels),
      attribute_label = factor(
        attribute_label,
        levels = rev(unname(attribute_labels))
      ),
      pct_label = scales::percent(pct_non_missing, accuracy = 0.1),
      category_label = paste(scales::comma(n_categories), "categories")
    )

  ggplot(plot_data, aes(x = pct_non_missing, y = attribute_label)) +
    geom_col(width = 0.65, fill = "#1B4965") +
    geom_text(
      aes(x = 0.04, label = category_label),
      hjust = 0,
      color = "white",
      fontface = "bold",
      size = 4.4
    ) +
    geom_text(
      aes(label = pct_label),
      hjust = -0.15,
      fontface = "bold",
      size = 4.6
    ) +
    scale_x_continuous(
      labels = scales::percent,
      breaks = seq(0, 1, 0.25),
      limits = c(0, 1.08),
      expand = expansion(mult = c(0, 0))
    ) +
    labs(
      title = "Attribute Coverage in the Cleaned Dartmouth Network",
      subtitle = paste(
        "Percent non-missing, with number of observed categories shown",
        "inside each bar"
      ),
      x = "Non-missing share",
      y = NULL
    ) +
    theme_minimal(base_size = 15) +
    theme(
      plot.title = element_text(face = "bold", size = 20),
      plot.subtitle = element_text(size = 13),
      panel.grid.minor = element_blank(),
      panel.grid.major.y = element_blank(),
      axis.text.y = element_text(size = 13),
      plot.margin = margin(15, 35, 15, 15)
    )
}

make_assortativity_plot <- function(assortativity_summary) {
  plot_data <- assortativity_summary |>
    pivot_longer(
      ends_with("_assort"),
      names_to = "attribute",
      values_to = "assortativity"
    ) |>
    mutate(
      attribute = str_remove(attribute, "_assort$"),
      attribute = recode(attribute, !!!attribute_labels),
      attribute = fct_reorder(attribute, assortativity)
    )

  ggplot(plot_data, aes(x = attribute, y = assortativity)) +
    geom_col(width = 0.7, fill = "#1B4965") +
    coord_flip() +
    labs(
      title = "Class Year Is the Strongest Source of Assortative Mixing",
      subtitle = "Dartmouth Facebook student network",
      x = NULL,
      y = "Assortativity"
    ) +
    theme_minimal(base_size = 14) +
    theme(
      plot.title = element_text(face = "bold"),
      panel.grid.minor = element_blank()
    )
}

make_year_composition_plot <- function(year_counts) {
  collapsed <- year_counts |>
    mutate(
      year_group = case_when(
        year %in% as.character(MAIN_YEARS) ~ year,
        year == "Missing" ~ "Missing",
        TRUE ~ "Other"
      )
    ) |>
    summarise(nodes = sum(nodes), .by = year_group) |>
    mutate(
      share = nodes / sum(nodes),
      year_group = factor(
        year_group,
        levels = c(as.character(MAIN_YEARS), "Missing", "Other")
      ),
      squares = round(share * 100)
    ) |>
    arrange(year_group)

  waffle_data <- collapsed |>
    tidyr::uncount(squares) |>
    mutate(
      square_id = row_number(),
      x = (square_id - 1L) %% 10L,
      y = floor((square_id - 1L) / 10L)
    )

  waffle_palette <- c(year_palette, Missing = "gray70", Other = "gray40")
  main_year_share <- sum(
    collapsed$share[as.character(collapsed$year_group) %in% as.character(MAIN_YEARS)]
  )

  ggplot(waffle_data, aes(x = x, y = -y, fill = year_group)) +
    geom_tile(color = "white", linewidth = 0.8, width = 0.95, height = 0.95) +
    scale_fill_manual(values = waffle_palette, drop = FALSE) +
    coord_equal(clip = "off") +
    annotate(
      "text",
      x = 4.5,
      y = -10.3,
      label = paste0(
        "Classes of 2006-2009 make up ",
        scales::percent(main_year_share, accuracy = 0.1),
        " of the cleaned network"
      ),
      size = 4,
      fontface = "bold"
    ) +
    labs(
      title = "Composition of the Cleaned Dartmouth Student Network",
      subtitle = "Each square represents about 1% of students",
      fill = "Group"
    ) +
    theme_void(base_size = 15) +
    theme(
      plot.title = element_text(face = "bold", hjust = 0.5, size = 20),
      plot.subtitle = element_text(hjust = 0.5, size = 12),
      legend.position = "right",
      legend.title = element_text(face = "bold"),
      legend.text = element_text(size = 12),
      plot.margin = margin(10, 10, 35, 10)
    )
}

save_main_years_network_plot <- function(
    graph,
    layout,
    path,
    width = 2200L,
    height = 1700L,
    resolution = 220L) {
  year_counts <- table(vertex_attr(graph, "year"))
  legend_labels <- paste0(
    names(year_palette),
    " (n = ",
    as.integer(year_counts[names(year_palette)]),
    ")"
  )

  png(path, width = width, height = height, res = resolution, bg = "white")
  on.exit(dev.off(), add = TRUE)
  old_par <- par(no.readonly = TRUE)
  on.exit(par(old_par), add = TRUE)
  par(mar = c(0.5, 0.5, 0.5, 0.5), bg = "white")

  plot(
    graph,
    layout = layout,
    vertex.color = year_palette[as.character(vertex_attr(graph, "year"))],
    vertex.size = 1.45,
    vertex.label = NA,
    vertex.frame.color = NA,
    edge.color = adjustcolor("gray35", alpha.f = 0.045),
    edge.width = 0.06,
    margin = 0
  )
  legend(
    "topright",
    legend = legend_labels,
    col = year_palette,
    pch = 19,
    pt.cex = 1.6,
    cex = 1,
    bty = "n",
    title = "Class Year"
  )
  invisible(path)
}

make_community_heatmap <- function(community_year_table) {
  community_labels <- community_year_table |>
    distinct(community, community_size) |>
    arrange(community) |>
    mutate(
      community_label = paste0("Community ", community, "  n = ", community_size)
    )

  plot_data <- community_year_table |>
    left_join(community_labels, by = c("community", "community_size")) |>
    mutate(
      community_label = factor(
        community_label,
        levels = rev(community_labels$community_label)
      ),
      year = factor(year, levels = as.character(MAIN_YEARS)),
      label = scales::percent(share, accuracy = 1),
      label_color = if_else(share >= 0.65, "#0B2F22", "white")
    )

  ggplot(plot_data, aes(x = year, y = community_label, fill = share)) +
    geom_tile(
      color = "#0B6B43",
      linewidth = 1.3,
      width = 0.94,
      height = 0.86
    ) +
    geom_text(
      aes(label = label, color = label_color),
      size = 4.4,
      fontface = "bold"
    ) +
    scale_color_identity() +
    scale_fill_gradient(
      low = "#133B2B",
      high = "#45C08A",
      labels = scales::percent,
      limits = c(0, 1)
    ) +
    scale_x_discrete(position = "top") +
    labs(x = NULL, y = NULL, fill = "Share") +
    theme_minimal(base_size = 15) +
    theme(
      plot.background = element_rect(fill = "white", color = NA),
      panel.background = element_rect(fill = "white", color = NA),
      panel.grid = element_blank(),
      axis.text.x = element_text(
        size = 13,
        face = "bold",
        color = "gray25",
        margin = margin(b = 8)
      ),
      axis.text.y = element_text(size = 12, face = "bold", color = "gray25"),
      axis.ticks = element_blank(),
      legend.position = "right",
      legend.title = element_text(size = 12, face = "bold"),
      legend.text = element_text(size = 11),
      plot.margin = margin(10, 15, 10, 10)
    )
}
