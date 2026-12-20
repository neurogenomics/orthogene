drop_non121 <- function(gene_map,
                        non121_strategy,
                        symbol_only = TRUE,
                        verbose = TRUE) {
    .SD <- NULL
    messager("Checking for genes without 1:1 orthologs.", v = verbose)
    #### Aggregate ####
    ## Aggregate the data so that we only consider duplicated 
    ## gene symbols as non-1:1
    if(isTRUE(symbol_only)){
        gene_map <- data.table::as.data.table(gene_map)
        if("support_n" %in% names(gene_map)){
            data.table::setorderv(gene_map,"support_n",-1)
        }
        ### Don't run this step if they're the only 2 cols.
        ## otherwise drop to 0 rows.
        if(!all(names(gene_map) %in% c("input_gene","ortholog_gene"))){
            gene_map <- gene_map[,.SD[1],by=c("input_gene","ortholog_gene")]    
        } 
    } 
    # Drop not just the extra rows (duplicates)
    # but ALL instances of genes that appear in more than 1 row.
    dup_input_genes <- unname(gene_map$input_gene)[
        duplicated(gene_map$input_gene)
    ]
    dup_ortholog_genes <- unname(gene_map$ortholog_gene)[
        duplicated(gene_map$ortholog_gene)
    ]
    #### Get strategy #####
    non121_strategy <- non121_strategy_opts(non121_strategy)
    agg_opts <- check_agg_opts()

    #### Drop input genes that have several orthologs (1:many) ####
    drop <- gene_map$input_gene %in% dup_input_genes
    if ((non121_strategy %in% c("dis", "dbs")) && any(drop)) {
        messager("Dropping",
            formatC(length(unique(gene_map$input_gene[drop])), big.mark = ","),
            "genes that have multiple ortholog_gene per input_gene (1:many).",
            v = verbose
        )
        gene_map <- gene_map[!drop, ]
    }
    #### Drop input genes that share an ortholog (many:1) ####
    drop <- gene_map$ortholog_gene %in% dup_ortholog_genes
    if ((non121_strategy %in% c("dos", "dbs", agg_opts)) && any(drop)) {
        messager("Dropping",
            formatC(length(unique(gene_map$input_gene[drop])), big.mark = ","),
            "genes that have multiple input_gene per ortholog_gene (many:1).",
            v = verbose
        )
        gene_map <- gene_map[!drop, ]
    }
    return(gene_map)
}
