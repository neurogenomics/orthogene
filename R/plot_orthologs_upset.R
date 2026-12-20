#' Plot ortholog method overlap
#'
#' Visualise the overlap of ortholog assignments across different
#' mapping methods using an area-proportional Euler diagram.
#'
#' Circle areas are scaled to the number of mappings produced by
#' each method. Overlap regions use transparent fills that naturally
#' blend the method colours.
#'
#' Requires the \pkg{eulerr} package (listed in \code{Suggests}).
#'
#' @param multi_map Output of \link[orthogene]{map_orthologs_multi}.
#' @param show_plot Print the plot.
#' @param fill_alpha Transparency of circle fills (0--1).
#' @param verbose Print messages.
#' @param ... Additional arguments passed to
#'   \link[eulerr]{plot.euler}.
#'
#' @return An Euler plot object (invisibly).
#'
#' @export
#' @examples
#' data("exp_mouse")
#' multi_map <- map_orthologs_multi(
#'     genes = rownames(exp_mouse)[seq_len(50)],
#'     input_species = "mouse",
#'     output_species = "human"
#' )
#' if (requireNamespace("eulerr", quietly = TRUE)) {
#'     plot_orthologs_upset(multi_map)
#' }
plot_orthologs_upset <- function(multi_map,
                                 show_plot = TRUE,
                                 fill_alpha = 0.35,
                                 verbose = TRUE,
                                 ...) {

    if (!requireNamespace("eulerr", quietly = TRUE)) {
        stop("Package 'eulerr' is required for this function. ",
             "Install it with: install.packages('eulerr')")
    }
    if (is.null(multi_map) || nrow(multi_map) == 0) {
        messager("No mapping data to plot.", v = verbose)
        return(invisible(NULL))
    }
    #### Build per-method sets ####
    all_methods <- unique(
        unlist(strsplit(multi_map$methods, ";", fixed = TRUE))
    )
    method_sets <- lapply(all_methods, function(m) {
        rows <- grepl(m, multi_map$methods, fixed = TRUE)
        paste0(multi_map$input_gene[rows], ":",
               multi_map$ortholog_gene[rows])
    })
    names(method_sets) <- all_methods
    method_sets <- method_sets[
        vapply(method_sets, length, integer(1)) > 0
    ]
    if (length(method_sets) < 2) {
        messager("Fewer than 2 methods returned results. ",
                 "Cannot create Euler diagram.", v = verbose)
        return(invisible(NULL))
    }
    #### Colours ####
    fill_colors <- method_fill_colors()
    cols <- fill_colors[names(method_sets)]
    #### Plot ####
    messager("Plotting Euler diagram for", length(method_sets),
             "methods and", nrow(multi_map), "unique mappings.",
             v = verbose)
    fit <- eulerr::euler(method_sets)
    p <- plot(fit,
              fills = list(fill = cols, alpha = fill_alpha),
              edges = list(col = cols, lwd = 2),
              labels = list(fontsize = 10),
              quantities = list(fontsize = 8),
              ...)
    if (isTRUE(show_plot)) {
        methods::show(p)
    }
    return(invisible(p))
}
