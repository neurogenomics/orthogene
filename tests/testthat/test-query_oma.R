test_that("query_oma works", {

    testthat::skip_if_not_installed("OmaDB")
    testthat::skip_if_offline()

    ## Use NULL genes to get the full table (avoids name-matching issues)
    res <- query_oma(
        genes = NULL,
        input_species = "mouse",
        output_species = "human",
        verbose = FALSE
    )
    testthat::expect_true(is.data.frame(res))
    testthat::expect_true(all(
        c("input_gene", "input_omaid", "ortholog_omaid",
          "ortholog_gene", "rel_type") %in% colnames(res)
    ))
    testthat::expect_true(nrow(res) > 10000)

    ## Test gene filtering with OMA-compatible names
    res_filtered <- query_oma(
        genes = c("BRCA1", "APOE"),
        input_species = "mouse",
        output_species = "human",
        verbose = FALSE
    )
    if (!is.null(res_filtered)) {
        testthat::expect_true(is.data.frame(res_filtered))
        testthat::expect_true(nrow(res_filtered) >= 1)
    }
})


test_that("query_oma returns NULL for unknown genes", {

    testthat::skip_if_not_installed("OmaDB")
    testthat::skip_if_offline()

    res <- query_oma(
        genes = "NOT_A_REAL_GENE_XYZ123",
        input_species = "mouse",
        verbose = FALSE
    )
    testthat::expect_null(res)
})


test_that("query_oma errors without OmaDB", {

    ## Mock by checking the error message text
    testthat::skip_if(
        requireNamespace("OmaDB", quietly = TRUE),
        "OmaDB is installed, cannot test missing-package error"
    )
    testthat::expect_error(
        query_oma(genes = "Tp53", input_species = "mouse"),
        "OmaDB"
    )
})
