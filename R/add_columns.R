add_columns <- function(gene_df2,
                        input_dict,
                        genes2,
                        gene_map,
                        standardise_genes,
                        verbose = TRUE) {

    #### Repeat rows of genes with several orthologs ####
    ## Only happens when non121_strategy keeps them.
    map_rows <- split(seq_len(nrow(gene_map)),
                      factor(gene_map$input_gene, unique(genes2)))
    map_rows <- unname(map_rows[genes2])
    df_rows <- rep(seq_along(genes2), lengths(map_rows))
    map_rows <- unlist(map_rows)
    if (length(df_rows) > length(genes2)) {
        gene_df2 <- gene_df2[df_rows, , drop = FALSE]
        genes2 <- genes2[df_rows]
    }
    #### Add input_gene col ####
    messager("Adding input_gene col to gene_df.", v = verbose)
    gene_df2$input_gene <- input_dict[genes2]
    #### Add input_gene_standard col ####
    if (as.logical(standardise_genes) && 
        ("input_gene_standard" %in% colnames(gene_map))) {
        messager("Adding input_gene_standard col to gene_df.", v = verbose)
        std_dict <- stats::setNames(
            gene_map$input_gene_standard,
            gene_map$input_gene
        )
        gene_df2$input_gene_standard <- std_dict[genes2]
    }
    #### Add ortholog_gene col ####
    messager("Adding ortholog_gene col to gene_df.", v = verbose)
    gene_df2$ortholog_gene <- stats::setNames(
        gene_map$ortholog_gene[map_rows],
        genes2
    )
    return(gene_df2)
}
