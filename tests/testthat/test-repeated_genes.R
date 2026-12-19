test_that("a vector with repeated genes can be converted", {

    res <- convert_orthologs(
        gene_df = c("Snca", "Snca", "Apoe"),
        gene_output = "columns",
        input_species = "mouse",
        output_species = "human",
        method = "homologene",
        verbose = FALSE
    )
    testthat::expect_equal(unname(res$ortholog_gene),
                           c("SNCA", "SNCA", "APOE"))
})

test_that("repeated genes cannot be row names, and the error says so", {

    testthat::expect_error(
        convert_orthologs(
            gene_df = data.frame(gene = c("Snca", "Snca", "Apoe")),
            gene_input = "gene",
            gene_output = "rownames",
            input_species = "mouse",
            output_species = "human",
            method = "homologene",
            verbose = FALSE
        ),
        "gene_output='columns'"
    )
})
