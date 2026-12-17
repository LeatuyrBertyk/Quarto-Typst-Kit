library(ggplot2)
library(tidyr)
library(latex2exp)

# Clean transparent theme suitable for embedding inside Typst `#panel()` cards
transparent_theme <- theme_bw() +
  theme(
    plot.background = element_rect(fill = "transparent", color = NA),
    panel.background = element_rect(fill = "white", color = "black"),
    legend.position = "bottom",
    legend.background = element_rect(fill = "transparent", color = NA),
    legend.key = element_rect(fill = "transparent", color = NA),
    legend.title = element_blank()
  )

# Create a log-log runtime comparison plot
create_plot <- function(data, x_col, x_label, title_tex, y_label = "") {
  ggplot(
    data,
    aes(
      x = .data[[x_col]],
      y = Time,
      color = Algorithm,
      shape = Algorithm,
      linetype = Algorithm
    )
  ) +
    geom_line(linewidth = 0.8) +
    geom_point(size = 2.5) +
    scale_x_log10() +
    scale_y_log10() +
    labs(title = TeX(title_tex), x = x_label, y = y_label) +
    transparent_theme
}

.render_state <- new.env(parent = emptyenv())
.render_state$block <- 0L

get_fig_dir <- function() {
  fig_dir <- if (
    isTRUE(getOption("knitr.in.progress")) &&
      requireNamespace("knitr", quietly = TRUE)
  ) {
    knitr::opts_chunk$get("fig.path")
  } else {
    NULL
  }
  if (is.null(fig_dir) || !nzchar(fig_dir)) {
    fig_dir <- "report_files/figure-typst"
  }
  fig_dir <- gsub("\\\\", "/", fig_dir)
  sub("/+$", "", fig_dir)
}

# Export plots as crisp transparent SVGs and emit a styled Typst `#panel()` grid
render_typst_block <- function(
  plot_list,
  block_title,
  source_text = "",
  width = 5,
  height = 5
) {
  fig_dir <- get_fig_dir()
  dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

  if (.render_state$block == 0L) {
    unlink(Sys.glob(paste0(fig_dir, "/panel_*.svg")))
  }
  .render_state$block <- .render_state$block + 1L

  img_tags <- character(length(plot_list))
  for (i in seq_along(plot_list)) {
    filename <- sprintf("%s/panel_%d_%d.svg", fig_dir, .render_state$block, i)
    ggsave(
      filename,
      plot = plot_list[[i]],
      width = width,
      height = height,
      bg = "transparent"
    )
    img_tags[i] <- sprintf('image("%s", width: 100%%)', filename)
  }

  grid_cols <- sprintf("(%s)", paste(rep("1fr", length(plot_list)), collapse = ", "))
  grid_body <- paste(img_tags, collapse = ",\n    ")
  source_arg <- if (source_text != "") {
    sprintf(',\n  source-text: "%s"', source_text)
  } else {
    ""
  }

  typst_code <- paste0(
    "```{=typst}\n",
    '#panel(\n',
    '  title: "', block_title, '"', source_arg, '\n',
    ")[\n",
    "  #grid(\n",
    "    columns: ", grid_cols, ",\n",
    "    gutter: 15pt,\n",
    "    ", grid_body, "\n",
    "  )\n",
    "]\n",
    "```\n"
  )

  cat(typst_code)
}
