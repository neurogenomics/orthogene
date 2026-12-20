#' Plot ortholog method overlap
#'
#' Show how many ortholog assignments are shared between mapping methods,
#' using an UpSet plot.
#'
#' Each bar is the number of mappings (pairs of an input gene and an ortholog)
#' found by one combination of methods and by no other method.
#' The dots below the bar show which methods these are.
#' The total number of mappings of each method is given next to its name.
#'
#' @param multi_map Output of \link[orthogene]{map_orthologs_multi}.
#' @param show_plot Print the plot.
#' @param verbose Print messages.
#'
#' @return A \code{patchwork} object.
#'   \code{NULL} if fewer than two methods returned results.
#'
#' @export
#' @importFrom patchwork wrap_plots
#' @examples
#' data("exp_mouse")
#' multi_map <- map_orthologs_multi(
#'     genes = rownames(exp_mouse)[seq_len(50)],
#'     input_species = "mouse",
#'     output_species = "human"
#' )
#' upset <- plot_orthologs_upset(multi_map)
plot_orthologs_upset <- function(multi_map,
                                 show_plot = TRUE,
                                 verbose = TRUE) {

    # Avoid confusing Biocheck
    methods <- method <- n <- included <- NULL

    if (is.null(multi_map) || nrow(multi_map) == 0) {
        messager("No mapping data to plot.", v = verbose)
        return(NULL)
    }
    #### Count mappings per combination of methods ####
    counts <- sort(table(multi_map$methods), decreasing = TRUE)
    combos <- strsplit(names(counts), ";", fixed = TRUE)
    all_methods <- sort(unique(unlist(combos)))
    if (length(all_methods) < 2) {
        messager("Fewer than 2 methods returned results.",
                 "Cannot show their overlap.", v = verbose)
        return(NULL)
    }
    bars <- data.frame(
        methods = factor(names(counts), levels = names(counts)),
        n = as.integer(counts)
    )
    #### Which methods belong to each combination ####
    dots <- expand.grid(methods = names(counts), method = all_methods,
                        stringsAsFactors = FALSE)
    dots$included <- mapply(
        function(combo, m) m %in% strsplit(combo, ";", fixed = TRUE)[[1]],
        dots$methods, dots$method
    )
    totals <- vapply(all_methods, function(m) {
        sum(bars$n[vapply(combos, function(x) m %in% x, logical(1))])
    }, numeric(1))
    ## Method with the most mappings at the top
    dots$methods <- factor(dots$methods, levels = names(counts))
    rows <- names(sort(totals))
    #### Plot ####
    messager("Plotting the overlap of", length(all_methods), "methods and",
             formatC(nrow(multi_map), big.mark = ",", format = "d"),
             "unique mappings.", v = verbose)
    no_x <- ggplot2::theme(
        axis.text.x = ggplot2::element_blank(),
        axis.ticks = ggplot2::element_blank(),
        panel.border = ggplot2::element_blank(),
        panel.grid.major.x = ggplot2::element_blank(),
        panel.grid.minor = ggplot2::element_blank()
    )
    bar_plot <- ggplot2::ggplot(bars, ggplot2::aes(x = methods, y = n)) +
        ggplot2::geom_col(width = .6, fill = "grey30") +
        ggplot2::geom_text(
            ggplot2::aes(label = formatC(n, big.mark = ",", format = "d")),
            vjust = -.5, size = 3.5
        ) +
        ggplot2::scale_y_continuous(
            labels = function(x) formatC(x, big.mark = ",", format = "d"),
            expand = ggplot2::expansion(mult = c(0, .1))
        ) +
        ggplot2::labs(x = NULL, y = "Mappings") +
        ggplot2::theme_bw() + no_x
    dot_plot <- ggplot2::ggplot(dots, ggplot2::aes(x = methods, y = method)) +
        ggplot2::geom_point(color = "grey85", size = 3.5) +
        ggplot2::geom_line(
            data = dots[dots$included, ],
            ggplot2::aes(group = methods), color = "grey30", linewidth = .8
        ) +
        ggplot2::geom_point(
            data = dots[dots$included, ], color = "grey30", size = 3.5
        ) +
        ggplot2::scale_y_discrete(
            limits = rows,
            labels = paste0(rows, " (",
                            formatC(totals[rows], big.mark = ",",
                                    format = "d"), ")")
        ) +
        ggplot2::labs(x = NULL, y = NULL) +
        ggplot2::theme_bw() + no_x +
        ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())
    p <- patchwork::wrap_plots(bar_plot, dot_plot, ncol = 1,
                               heights = c(3, 1))
    if (isTRUE(show_plot)) {
        methods::show(p)
    }
    return(p)
}
