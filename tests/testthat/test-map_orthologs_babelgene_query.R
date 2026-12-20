test_that("map_orthologs_babelgene only returns queried genes", {

    #### non-human ==> human ####
    mouse_genes <- c("Snca", "Trem2", "Apoe", "Gapdh")
    gm1 <- orthogene:::map_orthologs_babelgene(
        genes = mouse_genes,
        input_species = "mouse",
        output_species = "human",
        verbose = FALSE
    )
    testthat::expect_setequal(gm1$input_gene, mouse_genes)
    #### human ==> non-human ####
    human_genes <- c("SNCA", "TREM2", "APOE", "GAPDH")
    gm2 <- orthogene:::map_orthologs_babelgene(
        genes = human_genes,
        input_species = "human",
        output_species = "mouse",
        verbose = FALSE
    )
    testthat::expect_setequal(gm2$input_gene, human_genes)
})

test_that("babelgene 1:1 filtering ignores genes that were not queried", {

    #### Mouse genes sharing one human ortholog, only one of them queried ####
    full <- orthogene:::all_genes_babelgene(species = "mouse",
                                            verbose = FALSE)
    pairs <- unique(data.frame(input = full$Gene.Symbol,
                               output = full$human_symbol))
    pairs <- pairs[pairs$input != "" & pairs$output != "", ]
    n_out <- table(pairs$input)
    n_in <- table(pairs$output)
    ## One ortholog from the mouse side, shared target on the human side
    many2one <- pairs[n_out[pairs$input] == 1 & n_in[pairs$output] == 2, ]
    query <- many2one$input[!duplicated(many2one$output)][seq_len(20)]

    res <- convert_orthologs(
        gene_df = query,
        input_species = "mouse",
        output_species = "human",
        method = "babelgene",
        non121_strategy = "drop_both_species",
        gene_output = "columns",
        verbose = FALSE
    )
    testthat::expect_setequal(res$input_gene, query)
})
