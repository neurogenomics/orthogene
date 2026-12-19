test_that("gene_output='columns' keeps the other columns of gene_df", {

    gene_df <- data.frame(
        gene = c("Snca", "notagene", "Apoe"),
        logFC = c(1.5, 0, -2),
        group = c("a", "b", "c")
    )
    res <- convert_orthologs(
        gene_df = gene_df,
        gene_input = "gene",
        gene_output = "columns",
        input_species = "mouse",
        output_species = "human",
        method = "homologene",
        verbose = FALSE
    )
    testthat::expect_true(
        all(c("gene", "logFC", "group", "input_gene", "ortholog_gene")
            %in% names(res))
    )
    ## Values must stay with their own gene
    testthat::expect_equal(unname(res$input_gene), c("Snca", "Apoe"))
    testthat::expect_equal(unname(res$ortholog_gene), c("SNCA", "APOE"))
    testthat::expect_equal(res$logFC, c(1.5, -2))
    testthat::expect_equal(res$group, c("a", "c"))
})

test_that("gene_output='columns' only returns gene columns for a vector", {

    res <- convert_orthologs(
        gene_df = c("Snca", "Apoe"),
        gene_output = "columns",
        input_species = "mouse",
        output_species = "human",
        method = "homologene",
        verbose = FALSE
    )
    testthat::expect_false("index" %in% names(res))
    testthat::expect_equal(unname(res$ortholog_gene), c("SNCA", "APOE"))
})

test_that("sorting rows works when gene_df has a single column", {

    ## Edge case from
    ## https://github.com/neurogenomics/orthogene/issues/34
    res <- convert_orthologs(
        gene_df = data.frame(gene = c("Snca", "Apoe"),
                             row.names = c("Snca", "Apoe")),
        gene_input = "gene",
        gene_output = "columns",
        sort_rows = TRUE,
        input_species = "mouse",
        output_species = "human",
        method = "homologene",
        verbose = FALSE
    )
    testthat::expect_s3_class(res, "data.frame")
    testthat::expect_equal(nrow(res), 2)
    testthat::expect_equal(unname(res$input_gene), res$gene)
    testthat::expect_equal(unname(res$ortholog_gene), toupper(res$gene))
})
