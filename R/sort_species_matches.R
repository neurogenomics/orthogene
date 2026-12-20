#' Sort species matches
#'
#' Put the best match first when a species query matches several organisms.
#' Exact matches come before partial ones (e.g. "Bos taurus" before
#' "Bos indicus x Bos taurus"). Ties are broken by the standard short ID
#' (e.g. "celegans" before "caelegprjna13758").
#'
#' @param orgs Organisms that matched the query.
#' @param species Species query.
#' @param search_cols Columns that were searched.
#'
#' @returns \code{orgs}, sorted.
#' @keywords internal
sort_species_matches <- function(orgs,
                                 species,
                                 search_cols) {
    short_id <- function(x) {
        x <- tolower(gsub("\\([^\\)]+\\)", "", as.character(x)))
        vapply(strsplit(trimws(x), "[ _]+"), function(w) {
            if (length(w) < 2) return(NA_character_)
            paste0(substr(w[[1]], 1, 1), w[[2]])
        }, character(1))
    }
    species <- tolower(unname(as.character(species)))
    exact <- Reduce(`|`, lapply(search_cols, function(col) {
        tolower(as.character(orgs[[col]])) %in% species
    }))
    id <- if ("id" %in% colnames(orgs)) tolower(orgs$id) else ""
    orgs[order(
        !exact,
        !id %in% short_id(species),
        !(id == short_id(orgs$scientific_name)) %in% TRUE
    ), ]
}
