test_that("an unsupported species is named in the error", {

    for (method in c("homologene", "babelgene")) {
        testthat::expect_error(
            convert_orthologs(
                gene_df = c("Snca", "Apoe"),
                input_species = "unicorn",
                output_species = "human",
                method = method,
                verbose = FALSE
            ),
            "'unicorn' is not available"
        )
        testthat::expect_error(
            convert_orthologs(
                gene_df = c("SNCA", "APOE"),
                input_species = "human",
                output_species = "unicorn",
                method = method,
                verbose = FALSE
            ),
            "'unicorn' is not available"
        )
    }
    testthat::expect_error(
        orthogene:::map_orthologs_gprofiler(
            genes = "SNCA",
            input_species = "unicorn",
            verbose = FALSE
        ),
        "'unicorn' is not available"
    )
})
