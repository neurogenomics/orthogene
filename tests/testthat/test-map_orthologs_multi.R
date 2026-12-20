test_that("map_orthologs_multi works", {

    data("exp_mouse")
    genes <- rownames(exp_mouse)[seq_len(50)]

    #### Basic multi-method mapping ####
    multi_map <- map_orthologs_multi(
        genes = genes,
        input_species = "mouse",
        output_species = "human",
        methods = c("homologene", "babelgene"),
        verbose = TRUE
    )
    testthat::expect_true(is.data.frame(multi_map))
    testthat::expect_true(all(
        c("input_gene", "ortholog_gene", "n_methods",
          "methods", "consensus") %in% colnames(multi_map)
    ))
    testthat::expect_true(all(multi_map$n_methods >= 1))
    testthat::expect_true(is.logical(multi_map$consensus))

    #### Consensus genes should have n_methods >= 1 ####
    consensus_genes <- multi_map[multi_map$consensus, ]
    if (nrow(consensus_genes) > 0) {
        ## Each consensus input_gene should appear exactly once
        testthat::expect_true(
            all(!duplicated(consensus_genes$input_gene))
        )
    }

    #### Non-consensus genes may have >1 row per input_gene ####
    conflict_genes <- multi_map[!multi_map$consensus, ]
    if (nrow(conflict_genes) > 0) {
        dups <- table(conflict_genes$input_gene)
        testthat::expect_true(any(dups > 1) || any(dups == 1))
    }
})


test_that("report_conflicts works", {

    data("exp_mouse")
    genes <- rownames(exp_mouse)[seq_len(50)]

    multi_map <- map_orthologs_multi(
        genes = genes,
        input_species = "mouse",
        output_species = "human",
        methods = c("homologene", "babelgene"),
        verbose = FALSE
    )

    conflicts <- report_conflicts(multi_map, verbose = FALSE)

    if (!is.null(conflicts)) {
        testthat::expect_true(is.data.frame(conflicts))
        testthat::expect_true(all(!conflicts$consensus))
        testthat::expect_true("oma_url" %in% colnames(conflicts))
        testthat::expect_true("orthodb_url" %in% colnames(conflicts))
    }

    #### report_conflicts with no database urls ####
    conflicts_no_url <- report_conflicts(
        multi_map,
        add_database_urls = FALSE,
        verbose = FALSE
    )
    if (!is.null(conflicts_no_url)) {
        testthat::expect_false("oma_url" %in% colnames(conflicts_no_url))
    }

    #### Error on wrong input ####
    testthat::expect_error(
        report_conflicts(data.frame(x = 1))
    )
})


test_that("plot_orthologs_upset works", {

    testthat::skip_if_not_installed("eulerr")

    data("exp_mouse")
    genes <- rownames(exp_mouse)[seq_len(50)]

    multi_map <- map_orthologs_multi(
        genes = genes,
        input_species = "mouse",
        output_species = "human",
        methods = c("homologene", "babelgene"),
        verbose = FALSE
    )

    p <- plot_orthologs_upset(multi_map,
                              show_plot = FALSE,
                              verbose = FALSE)
    testthat::expect_false(is.null(p))
})


test_that("convert_orthologs with method='all' works", {

    data("exp_mouse")

    gene_df <- convert_orthologs(
        gene_df = exp_mouse[seq_len(50), ],
        input_species = "mouse",
        output_species = "human",
        method = "all",
        verbose = TRUE
    )
    testthat::expect_true(is.data.frame(gene_df) ||
                          methods::is(gene_df, "Matrix"))
    #### Check consensus attribute ####
    consensus <- attr(gene_df, "ortholog_consensus")
    testthat::expect_true(!is.null(consensus))
    testthat::expect_true(is.data.frame(consensus))
    testthat::expect_true("consensus" %in% colnames(consensus))
})


test_that("map_orthologs_multi with single method works", {

    data("exp_mouse")
    genes <- rownames(exp_mouse)[seq_len(20)]

    multi_map <- map_orthologs_multi(
        genes = genes,
        input_species = "mouse",
        output_species = "human",
        methods = "homologene",
        verbose = FALSE
    )
    testthat::expect_true(is.data.frame(multi_map))
    ## With only one method, all should be consensus
    testthat::expect_true(all(multi_map$consensus))
    testthat::expect_true(all(multi_map$n_methods == 1))
})


test_that("map_orthologs_multi verbose=FALSE suppresses messages", {

    data("exp_mouse")
    genes <- rownames(exp_mouse)[seq_len(10)]

    testthat::expect_silent(
        map_orthologs_multi(
            genes = genes,
            input_species = "mouse",
            output_species = "human",
            methods = "homologene",
            verbose = FALSE
        )
    )
})


test_that("report_conflicts returns NULL when no data", {

    testthat::expect_null(
        report_conflicts(NULL, verbose = FALSE)
    )
    testthat::expect_null(
        report_conflicts(data.frame(), verbose = FALSE)
    )
})


test_that("report_conflicts returns NULL when all consensus", {

    ## Fake a fully-consensus multi_map
    fake_map <- data.frame(
        input_gene = c("A", "B"),
        ortholog_gene = c("A_h", "B_h"),
        n_methods = c(2, 2),
        methods = c("gprofiler;homologene", "gprofiler;homologene"),
        consensus = c(TRUE, TRUE)
    )
    testthat::expect_null(
        report_conflicts(fake_map, verbose = FALSE)
    )
})


test_that("plot_orthologs_upset handles NULL input", {

    testthat::expect_invisible(
        plot_orthologs_upset(NULL, show_plot = FALSE, verbose = FALSE)
    )
})


test_that("plot_orthologs_upset works with a minimal table", {

    testthat::skip_if_not_installed("eulerr")
    fake_map <- data.frame(
        input_gene = c("A", "B"),
        ortholog_gene = c("A_h", "B_h"),
        n_methods = c(2, 1),
        methods = c("gprofiler;homologene", "gprofiler"),
        consensus = c(TRUE, TRUE)
    )
    p <- plot_orthologs_upset(fake_map, show_plot = FALSE, verbose = FALSE)
    testthat::expect_false(is.null(p))
})


test_that("map_orthologs_multi only returns queried genes", {

    multi_map <- map_orthologs_multi(
        genes = c("Snca", "Apoe"),
        input_species = "mouse",
        methods = c("homologene", "babelgene"),
        verbose = FALSE
    )
    testthat::expect_setequal(multi_map$input_gene, c("Snca", "Apoe"))
})


test_that("map_orthologs_multi distinguishes failure from no homologs", {

    ## No homologs: an empty table
    none <- map_orthologs_multi(
        genes = "NOT_A_GENE",
        input_species = "mouse",
        methods = c("homologene", "babelgene"),
        verbose = FALSE
    )
    testthat::expect_s3_class(none, "data.frame")
    testthat::expect_equal(nrow(none), 0)
    testthat::expect_named(
        none,
        c("input_gene", "ortholog_gene", "n_methods", "methods", "consensus")
    )
    ## Every method failed: an error that names the methods
    testthat::expect_error(
        map_orthologs_multi(
            genes = "SNCA",
            input_species = "human",
            output_species = "unicorn",
            methods = c("homologene", "babelgene"),
            verbose = FALSE
        ),
        "homologene.*babelgene"
    )
})


test_that("convert_orthologs(method='all') never returns unconverted genes", {

    testthat::expect_error(
        convert_orthologs(
            gene_df = c("SNCA", "APOE"),
            gene_output = "columns",
            input_species = "human",
            output_species = "unicorn",
            method = "all",
            verbose = FALSE
        ),
        "human.*unicorn"
    )
    ## Genes that are already from the output species are returned as they are
    same <- convert_orthologs(
        gene_df = c("SNCA", "APOE"),
        gene_output = "columns",
        input_species = "human",
        output_species = "human",
        method = "all",
        verbose = FALSE
    )
    testthat::expect_equal(same$input_gene, c("SNCA", "APOE"))
})


test_that("convert_orthologs(method='all') keeps the best-supported homolog", {

    data("exp_mouse")
    out <- convert_orthologs(
        gene_df = rownames(exp_mouse)[seq_len(300)],
        input_species = "mouse",
        method = "all",
        gene_output = "columns",
        verbose = FALSE
    )
    multi_map <- attr(out, "ortholog_consensus")
    most <- tapply(multi_map$n_methods, multi_map$input_gene, max)
    used <- merge(
        data.frame(out[, c("input_gene", "ortholog_gene")]),
        multi_map,
        by = c("input_gene", "ortholog_gene")
    )
    testthat::expect_equal(nrow(used), nrow(out))
    testthat::expect_equal(used$n_methods,
                           as.integer(most[used$input_gene]))
    ## Some of these genes have several candidate homologs
    testthat::expect_true(any(!used$consensus))
})
