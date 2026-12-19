add_rowcol_names <- function(gene_df2,
                             orth_dict,
                             genes2,
                             gene_output,
                             verbose = TRUE) {
    #### Add genes as rownames ####
    if (gene_output %in% gene_output_opts(rownames_opts = TRUE)) {
        messager("Setting ortholog_gene to rownames.", v = verbose)
        new_names <- orth_dict[genes2]
        if (is.data.frame(gene_df2) && anyDuplicated(new_names) > 0) {
            stop_msg <- paste0(
                "Some genes appear more than once, ",
                "so they can't be used as row names.\n",
                "Use gene_output='columns', or supply a matrix and set ",
                "agg_fun (e.g. 'sum') to aggregate them."
            )
            stop(stop_msg)
        }
        rownames(gene_df2) <- new_names
        gene_output <- "rownames"
    }
    #### Add genes as colnames ####
    if (tolower(gene_output) %in% gene_output_opts(colnames_opts = TRUE)) {
        messager("Setting ortholog_gene to colnames.", v = verbose)
        colnames(gene_df2) <- orth_dict[genes2]
        gene_output <- "colnames"
    }
    return(gene_df2)
}
