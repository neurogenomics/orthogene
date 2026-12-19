find_all_nas <- function(v) {
    v <- unname(v)
    ## Case matters: "na" and "nan" are fly genes
    ## (narrow abdomen and nanchung).
    ## babelgene returns "" for homologs without a gene symbol.
    is.na(v) |
        as.character(v) %in% c("", "NA", "N/A", "n/a", "NaN", "NA_character_")
}
