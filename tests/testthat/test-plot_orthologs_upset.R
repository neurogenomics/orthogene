multi_map <- data.frame(
    input_gene = c("A", "B", "C", "C", "D", "E"),
    ortholog_gene = c("A1", "B1", "C1", "C2", "D1", "E1"),
    n_methods = c(3, 3, 2, 1, 1, 1),
    methods = c("babelgene;gprofiler;homologene",
                "babelgene;gprofiler;homologene",
                "gprofiler;homologene",
                "babelgene", "babelgene", "homologene"),
    consensus = c(TRUE, TRUE, FALSE, FALSE, TRUE, TRUE)
)

test_that("plot_orthologs_upset counts mappings per combination", {

    p <- plot_orthologs_upset(multi_map, show_plot = FALSE, verbose = FALSE)
    testthat::expect_s3_class(p, "patchwork")
    bars <- p[[1]]$data
    ## Largest combination first, and each mapping is counted once
    testthat::expect_equal(bars$n, c(2, 2, 1, 1))
    testthat::expect_equal(sum(bars$n), nrow(multi_map))
    testthat::expect_setequal(as.character(bars$methods), multi_map$methods)
    ## Draws without errors or warnings
    f <- tempfile(fileext = ".pdf")
    testthat::expect_no_warning(
        ggplot2::ggsave(f, p, width = 7, height = 5)
    )
    testthat::expect_true(file.exists(f))
})

test_that("plot_orthologs_upset marks the methods of each combination", {

    p <- plot_orthologs_upset(multi_map, show_plot = FALSE, verbose = FALSE)
    dots <- p[[2]]$data
    ## 4 combinations x 3 methods
    testthat::expect_equal(nrow(dots), 12)
    shown <- dots[dots$included, ]
    testthat::expect_equal(
        sort(unique(shown$method[shown$methods == "gprofiler;homologene"])),
        c("gprofiler", "homologene")
    )
})

test_that("plot_orthologs_upset returns NULL when there is nothing to compare", {

    testthat::expect_null(
        plot_orthologs_upset(NULL, show_plot = FALSE, verbose = FALSE)
    )
    testthat::expect_null(
        plot_orthologs_upset(multi_map[4:5, ], show_plot = FALSE,
                             verbose = FALSE)
    )
})
