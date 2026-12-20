#' Query OMA for ortholog validation
#'
#' Look up genes in the OMA (Orthologous MAtrix) database to validate
#' or resolve conflicting ortholog assignments from
#' \link[orthogene]{map_orthologs_multi}.
#'
#' Uses \link[OmaDB]{getGenomePairs} to retrieve all pairwise orthologs
#' between two species in a single bulk query, then optionally filters to
#' the requested genes.
#'
#' \strong{Note on gene name matching:} OMA uses UniProt/SwissProt canonical
#' identifiers (e.g. \code{"BRCA1_MOUSE"}), not HGNC gene symbols.
#' When \code{genes} is supplied, matching is performed against the gene
#' portion of the canonical ID (before the species suffix) using
#' case-insensitive comparison. Some genes may not match due to naming
#' differences (e.g. OMA uses \code{"P53"} while HGNC uses \code{"TP53"}).
#' Set \code{genes = NULL} to retrieve the full mapping table and perform
#' custom matching.
#'
#' Requires the \pkg{OmaDB} Bioconductor package (listed in \code{Suggests}).
#'
#' @param genes Character vector of gene symbols to query.
#'   If \code{NULL}, all orthologs between the two species are returned.
#' @param input_species Input species name.
#' @param output_species Output species name (default \code{"human"}).
#' @param rel_type Optional relationship type filter
#'   (e.g. \code{"1:1"}, \code{"1:n"}, \code{"m:1"}, \code{"m:n"}).
#'   Set to \code{NULL} (default) to return all types.
#' @param verbose Print messages.
#'
#' @return A \code{data.frame} with columns:
#' \describe{
#'   \item{\code{input_gene}}{Gene portion of the canonical ID of the
#'     input species protein (e.g. \code{"BRCA1"}).}
#'   \item{\code{input_canonical}}{Canonical ID of the input species protein
#'     (e.g. \code{"BRCA1_MOUSE"}).}
#'   \item{\code{input_omaid}}{OMA identifier of the input protein.}
#'   \item{\code{ortholog_gene}}{Gene portion of the canonical ID of the
#'     ortholog protein.}
#'   \item{\code{ortholog_canonical}}{Canonical ID of the ortholog protein.}
#'   \item{\code{ortholog_omaid}}{OMA identifier of the ortholog.}
#'   \item{\code{rel_type}}{OMA relationship type
#'     (e.g. \code{"1:1"}, \code{"1:n"}, \code{"m:1"}, \code{"m:n"}).}
#' }
#' Returns \code{NULL} if no results are found.
#'
#' @export
#' @examples
#' if (requireNamespace("OmaDB", quietly = TRUE)) {
#'     oma_res <- query_oma(
#'         genes = c("Tp53", "Brca1"),
#'         input_species = "mouse"
#'     )
#' }
query_oma <- function(genes = NULL,
                      input_species,
                      output_species = "human",
                      rel_type = NULL,
                      verbose = TRUE) {

    if (!requireNamespace("OmaDB", quietly = TRUE)) {
        stop("Package 'OmaDB' is required for this function. ",
             "Install it with: BiocManager::install('OmaDB')")
    }
    #### Remove empty/NA genes ####
    if (!is.null(genes)) {
        genes <- genes[!is.na(genes) & genes != ""]
        if (length(genes) == 0) {
            messager("No valid gene names provided.", v = verbose)
            return(NULL)
        }
    }
    #### Map species to taxonomy IDs ####
    input_tax <- as.integer(map_species(
        species = input_species,
        method = "gprofiler",
        output_format = "taxonomy_id",
        verbose = verbose
    ))
    output_tax <- as.integer(map_species(
        species = output_species,
        method = "gprofiler",
        output_format = "taxonomy_id",
        verbose = verbose
    ))
    #### Bulk query via getGenomePairs ####
    messager("Querying OMA for all", input_species, "==>",
             output_species, "orthologs.", v = verbose)
    pairs <- tryCatch(
        OmaDB::getGenomePairs(
            genome_id1 = input_tax,
            genome_id2 = output_tax,
            rel_type = rel_type
        ),
        error = function(e) {
            messager("OMA query failed:", conditionMessage(e),
                     v = verbose)
            NULL
        }
    )
    if (is.null(pairs) || nrow(pairs) == 0) {
        messager("No OMA orthologs found.", v = verbose)
        return(NULL)
    }
    messager("Retrieved", nrow(pairs), "OMA ortholog pairs.",
             v = verbose)
    #### Build tidy output ####
    ## OMA uses UniProt canonical IDs (e.g. "BRCA1_MOUSE").
    ## Extract the gene portion before the species suffix for matching.
    input_canonical <- pairs$entry_1.canonicalid
    output_canonical <- pairs$entry_2.canonicalid
    input_gene_short <- sub("_[A-Z0-9]+$", "", input_canonical)
    output_gene_short <- sub("_[A-Z0-9]+$", "", output_canonical)
    result <- data.frame(
        input_gene = input_gene_short,
        input_canonical = input_canonical,
        input_omaid = pairs$entry_1.omaid,
        ortholog_gene = output_gene_short,
        ortholog_canonical = output_canonical,
        ortholog_omaid = pairs$entry_2.omaid,
        rel_type = pairs$rel_type,
        stringsAsFactors = FALSE
    )
    #### Filter to requested genes ####
    if (!is.null(genes)) {
        genes_upper <- toupper(genes)
        result <- result[
            toupper(result$input_gene) %in% genes_upper, ,
            drop = FALSE
        ]
        if (nrow(result) == 0) {
            messager("None of the requested genes found in OMA results.",
                     v = verbose)
            return(NULL)
        }
        messager("Matched", length(unique(result$input_gene)), "/",
                 length(genes), "requested genes.", v = verbose)
    }
    rownames(result) <- NULL
    return(result)
}
