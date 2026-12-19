test_that("genes without a name are treated as missing", {

    testthat::expect_equal(
        orthogene:::find_all_nas(c("", "ACE", NA, "N/A")),
        c(TRUE, FALSE, TRUE, TRUE)
    )
})

test_that("homologs without a name do not make a gene look one-to-many", {

    ## babelgene also links mouse Ace to a human gene without a symbol ("").
    gene_map <- data.frame(
        input_gene = c("Ace", "Ace", "Apoe"),
        ortholog_gene = c("ACE", "", "APOE")
    )
    gene_map <- orthogene:::drop_nonorth_genes(gene_map, verbose = FALSE)
    gene_map <- orthogene:::drop_non121(
        gene_map,
        non121_strategy = "drop_both_species",
        verbose = FALSE
    )
    testthat::expect_equal(gene_map$ortholog_gene, c("ACE", "APOE"))
})

test_that("the fly genes na and nan are not treated as missing", {

    ## "na" (narrow abdomen) and "nan" (nanchung) are real gene symbols.
    testthat::expect_equal(
        orthogene:::find_all_nas(c("na", "nan", "NA", "NaN", "n/a")),
        c(FALSE, FALSE, TRUE, TRUE, TRUE)
    )
    res <- convert_orthologs(
        gene_df = c("na", "wg"),
        input_species = "fly",
        output_species = "human",
        method = "homologene",
        gene_output = "columns",
        verbose = FALSE
    )
    testthat::expect_setequal(res$ortholog_gene, c("NALCN", "WNT1"))
})
