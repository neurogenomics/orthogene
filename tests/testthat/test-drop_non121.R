test_that("drop_non121 messages name the right relationship", {

    get_messages <- function(gene_map, strategy) {
        testthat::capture_messages(
            drop_non121(gene_map, non121_strategy = strategy)
        )
    }
    #### 1:many: one input gene with three homologs ####
    one2many <- data.frame(input_gene = c("A", "A", "A", "B"),
                           ortholog_gene = c("x", "y", "w", "z"))
    msg <- get_messages(one2many, "drop_both_species")
    testthat::expect_match(msg, "Dropping 1 genes .*\\(1:many\\)", all = FALSE)
    testthat::expect_false(any(grepl("many:1", msg)))

    #### many:1: three input genes that share one homolog ####
    many2one <- data.frame(input_gene = c("A", "C", "D", "B"),
                           ortholog_gene = c("x", "x", "x", "z"))
    msg <- get_messages(many2one, "drop_both_species")
    testthat::expect_match(msg, "Dropping 3 genes .*\\(many:1\\)", all = FALSE)
    testthat::expect_false(any(grepl("1:many", msg)))

    #### No message when the first filter already dropped the genes ####
    both <- data.frame(input_gene = c("A", "A", "C", "C"),
                       ortholog_gene = c("x", "y", "x", "y"))
    msg <- get_messages(both, "drop_both_species")
    testthat::expect_match(msg, "Dropping 2 genes .*\\(1:many\\)", all = FALSE)
    testthat::expect_false(any(grepl("many:1", msg)))
})

test_that("drop_non121 strategies keep the right genes", {

    #### A is 1:many, C and D are many:1, B is 1:1 ####
    gene_map <- data.frame(input_gene = c("A", "A", "B", "C", "D"),
                           ortholog_gene = c("x", "y", "z", "w", "w"))
    kept <- function(strategy) {
        unique(drop_non121(gene_map, strategy, verbose = FALSE)$input_gene)
    }
    testthat::expect_equal(kept("drop_both_species"), "B")
    testthat::expect_equal(kept("drop_input_species"), c("B", "C", "D"))
    testthat::expect_equal(kept("drop_output_species"), c("A", "B"))
    testthat::expect_equal(kept("keep_both_species"), c("A", "B", "C", "D"))
})
