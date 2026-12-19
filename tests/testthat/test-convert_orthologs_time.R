test_that("convert_orthologs returns no rows when no gene can be mapped", {

    res <- convert_orthologs(
        gene_df = c("notagene1", "notagene2"),
        input_species = "mouse",
        output_species = "human",
        method = "homologene",
        gene_output = "columns",
        verbose = FALSE
    )
    testthat::expect_equal(nrow(res), 0)
    testthat::expect_true(all(c("input_gene", "ortholog_gene") %in% names(res)))
})

test_that("convert_orthologs does not overwrite a column named 'time'", {

    gene_df <- data.frame(time = c(10, 20), row.names = c("Snca", "Apoe"))
    res <- convert_orthologs(
        gene_df = gene_df,
        gene_input = "rownames",
        gene_output = "rownames",
        input_species = "mouse",
        output_species = "human",
        method = "homologene",
        verbose = FALSE
    )
    testthat::expect_equal(res[c("SNCA", "APOE"), "time"], c(10, 20))
})
