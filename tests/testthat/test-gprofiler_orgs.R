test_that("stored g:Profiler organisms use current IDs", {

    orgs <- orthogene:::get_orgdb_gprofiler(use_local = TRUE, verbose = FALSE)
    ## g:Profiler replaced "dananassae", so queries with it fail.
    testthat::expect_false("dananassae" %in% orgs$id)
    testthat::expect_true("Drosophila ananassae" %in% orgs$scientific_name)
    testthat::expect_equal(anyDuplicated(orgs$id), 0)
    testthat::expect_true(
        all(c("hsapiens", "mmusculus", "rnorvegicus", "drerio",
              "dmelanogaster", "celegans") %in% orgs$id)
    )
})
