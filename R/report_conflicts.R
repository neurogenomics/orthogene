#' Report conflicting ortholog assignments
#'
#' Extract genes where different mapping methods disagree on the
#' ortholog assignment.
#'
#' @param multi_map Output of \link[orthogene]{map_orthologs_multi}.
#' @param add_database_urls Append columns with search URLs for
#'   orthology databases (OMA, OrthoDB).
#' @param verbose Print messages.
#'
#' @return A \code{data.frame} containing only the rows from
#'   \code{multi_map} where \code{consensus == FALSE}, i.e. genes
#'   with conflicting assignments.
#'   If \code{add_database_urls = TRUE}, additional columns
#'   \code{oma_url} and \code{orthodb_url} are appended.
#'   Returns \code{NULL} if no conflicts are found.
#'
#' @export
#' @examples
#' data("exp_mouse")
#' multi_map <- map_orthologs_multi(
#'     genes = rownames(exp_mouse)[seq_len(50)],
#'     input_species = "mouse",
#'     output_species = "human"
#' )
#' conflicts <- report_conflicts(multi_map)
report_conflicts <- function(multi_map,
                             add_database_urls = TRUE,
                             verbose = TRUE) {

    if (is.null(multi_map) || nrow(multi_map) == 0) {
        messager("No mapping data provided.", v = verbose)
        return(NULL)
    }
    if (!"consensus" %in% colnames(multi_map)) {
        stop("multi_map does not appear to be output from ",
             "map_orthologs_multi(). Missing 'consensus' column.")
    }
    conflicts <- multi_map[!multi_map$consensus, , drop = FALSE]
    if (nrow(conflicts) == 0) {
        messager("No conflicting assignments found.", v = verbose)
        return(NULL)
    }
    n_genes <- length(unique(conflicts$input_gene))
    messager(n_genes, "genes with conflicting ortholog assignments.",
             v = verbose)
    #### Optionally add database URLs ####
    if (isTRUE(add_database_urls)) {
        conflicts$oma_url <- paste0(
            "https://omabrowser.org/oma/search/?query=",
            conflicts$input_gene
        )
        conflicts$orthodb_url <- paste0(
            "https://www.orthodb.org/?query=",
            conflicts$input_gene
        )
    }
    rownames(conflicts) <- NULL
    return(conflicts)
}
