#' Map orthologs across multiple methods
#'
#' Query all available ortholog mapping backends and merge results into a
#' single table showing which methods support each assignment.
#'
#' For each input gene the function calls \link[orthogene]{map_orthologs}
#' once per method, then merges the per-method results.
#' A \code{consensus} column is added that is \code{TRUE} when every method
#' that returned a hit for a given input gene agrees on the same single
#' ortholog.
#'
#' When conflicting assignments exist, an informative message is printed
#' suggesting that users consult specialised orthology databases
#' (OMA, inParanoid, eggNOG, OrthoDB) for further inspection.
#'
#' @param genes Gene list.
#' @param input_species Name of the input species.
#' @param output_species Name of the output species.
#' @param methods Character vector of methods to query.
#'   Defaults to \code{c("gprofiler", "homologene", "babelgene")}.
#' @param standardise_genes Standardise gene names first.
#' @param mthreshold Maximum number of ortholog names per gene.
#' @param verbose Print messages.
#' @param ... Additional arguments passed to \link[orthogene]{map_orthologs}.
#'
#' @return A \code{data.frame} with the columns below. It has no rows if none of
#' the genes have a known homolog. \code{NULL} if the input and output species
#' are the same. An error is raised if every method fails,
#' e.g. because none of them support the species.
#' \describe{
#'   \item{\code{input_gene}}{Original gene name.}
#'   \item{\code{ortholog_gene}}{Mapped ortholog gene name.}
#'   \item{\code{n_methods}}{Number of methods supporting this mapping.}
#'   \item{\code{methods}}{Semicolon-separated list of supporting methods.}
#'   \item{\code{consensus}}{Logical; \code{TRUE} when all methods that
#'     returned a hit for this input gene agree on the same ortholog.}
#' }
#'
#' @export
#' @importFrom data.table rbindlist
#' @examples
#' data("exp_mouse")
#' multi_map <- map_orthologs_multi(
#'     genes = rownames(exp_mouse)[seq_len(50)],
#'     input_species = "mouse",
#'     output_species = "human"
#' )
map_orthologs_multi <- function(genes,
                                input_species,
                                output_species = "human",
                                methods = c("gprofiler",
                                            "homologene",
                                            "babelgene"),
                                standardise_genes = FALSE,
                                mthreshold = Inf,
                                verbose = TRUE,
                                ...) {

    # Avoid confusing Biocheck
    input_gene <- ortholog_gene <- method <- n_methods <- NULL

    messager("Querying orthologs across",
             length(methods), "methods:",
             paste(methods, collapse = ", "),
             v = verbose)
    #### Query each method ####
    failed <- list()
    res_list <- lapply(methods, function(m) {
        tryCatch(
            {
                gm <- map_orthologs(
                    genes = genes,
                    input_species = input_species,
                    output_species = output_species,
                    standardise_genes = standardise_genes,
                    method = m,
                    mthreshold = mthreshold,
                    verbose = verbose,
                    ...
                )
                if (!is.null(gm) && nrow(gm) > 0) {
                    gm$method <- m
                    ## Keep only the core columns
                    gm <- gm[, c("input_gene", "ortholog_gene", "method"),
                              drop = FALSE]
                }
                gm
            },
            error = function(e) {
                failed[[m]] <<- conditionMessage(e)
                messager("Method", m, "failed for",
                         input_species, "==>", output_species, ":",
                         conditionMessage(e),
                         v = verbose)
                NULL
            }
        )
    })
    #### Stop if every method failed ####
    ## Otherwise convert_orthologs() can't tell this from the input already
    ## being the right species, and would return the genes unconverted.
    if (length(failed) == length(methods)) {
        stop("All methods failed for ", input_species, " ==> ",
             output_species, ":\n",
             paste0(" - ", names(failed), ": ", unlist(failed),
                    collapse = "\n"))
    }
    #### Combine ####
    ## map_orthologs() returns NULL when both species are the same.
    res_list <- Filter(Negate(is.null), res_list)
    if (length(res_list) == 0) {
        return(NULL)
    }
    no_homologs <- data.frame(
        input_gene = character(),
        ortholog_gene = character(),
        n_methods = integer(),
        methods = character(),
        consensus = logical()
    )
    res_list <- Filter(function(x) nrow(x) > 0, res_list)
    if (length(res_list) == 0) {
        messager("No methods returned results.", v = verbose)
        return(no_homologs)
    }
    merged <- data.table::rbindlist(res_list, fill = TRUE)
    #### Remove rows with empty or NA gene names ####
    ## Includes placeholders such as the "N/A" that g:Profiler returns
    ## for genes it could not map.
    merged <- merged[
        ## "na" and "nan" are real fly genes, so only check for missing
        !is.na(input_gene) & input_gene != "" &
        !find_all_nas(ortholog_gene) & ortholog_gene != ""
    ]
    if (nrow(merged) == 0) {
        messager("No methods returned results.", v = verbose)
        return(no_homologs)
    }
    #### Summarise per unique mapping ####
    merged_summary <- merged[,
        list(
            ## Backends can return the same pair in several rows
            ## (e.g. one per Ensembl ID), so count methods, not rows.
            n_methods = length(unique(method)),
            methods = paste(sort(unique(method)), collapse = ";")
        ),
        by = list(input_gene, ortholog_gene)
    ]
    #### Determine consensus ####
    ## For each input_gene count unique orthologs.
    ## consensus == TRUE if there is exactly one unique ortholog.
    orthologs_per_gene <- merged_summary[,
        list(n_orthologs = length(unique(ortholog_gene))),
        by = list(input_gene)
    ]
    merged_summary <- merge(
        merged_summary,
        orthologs_per_gene,
        by = "input_gene",
        all.x = TRUE
    )
    merged_summary$consensus <- merged_summary$n_orthologs == 1L
    merged_summary$n_orthologs <- NULL
    #### Order ####
    merged_summary <- merged_summary[
        order(-n_methods, input_gene, ortholog_gene)
    ]
    merged_summary <- as.data.frame(merged_summary)
    #### Conflict message ####
    n_conflict <- sum(!merged_summary$consensus[
        !duplicated(merged_summary$input_gene)
    ])
    n_total <- length(unique(merged_summary$input_gene))
    if (n_conflict > 0) {
        messager(
            "orthogene::map_orthologs_multi():\n  ",
            n_conflict, "/", n_total,
            "input genes have conflicting ortholog assignments",
            "across methods.\n  ",
            "Consider consulting specialised orthology databases\n  ",
            "(OMA, inParanoid, eggNOG, OrthoDB) for these genes.",
            v = verbose
        )
    } else {
        messager(
            "orthogene::map_orthologs_multi():\n  ",
            "All", n_total,
            "mapped genes have consistent assignments across methods.",
            v = verbose
        )
    }
    return(merged_summary)
}
