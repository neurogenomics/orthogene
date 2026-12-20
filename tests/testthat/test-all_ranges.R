test_that("all_ranges covers non-numeric chromosome names", {

    ## Fly, worm/yeast and bird naming schemes.
    chroms <- sub(":.*", "", orthogene:::all_ranges())
    testthat::expect_true(all(c("2L", "3R", "IV", "XVI", "X", "Z", "1")
                              %in% chroms))
    testthat::expect_equal(anyDuplicated(chroms), 0)
})
