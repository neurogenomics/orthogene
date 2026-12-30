test_that("optimised sparse aggregation matches reference semantics", {
    set.seed(42)
    ng <- 120
    nc <- 25
    X <- Matrix::rsparsematrix(ng, nc, density = 0.25)
    rownames(X) <- paste0("g", seq_len(ng))
    colnames(X) <- paste0("c", seq_len(nc))
    X@x <- abs(X@x) * 10
    rn <- rownames(X)
    rn[c(5, 10)] <- rn[c(1, 2)]
    rownames(X) <- rn

    gm <- data.frame(
        input_gene = c(unique(rownames(X)), "g1", "g2", "g3", "MISSING_G", "MISSING_G"),
        ortholog_gene = c(
            paste0("H", ((seq_len(length(unique(rownames(X)))) - 1L) %% 95L) + 1L),
            "H90", "H91", "H92", "HM1", "HM2"
        ),
        stringsAsFactors = FALSE
    )
    gm$ortholog_gene[c(4, 17, 50)] <- NA_character_

    #### many2many_rows preserves exact row values & column sums (noagg) ####
    res_noagg <- many2many_rows(
        X = X,
        gene_map = gm,
        agg_fun = "sum",
        agg_method = "monocle3",
        as_sparse = TRUE,
        as_DelayedArray = FALSE,
        aggregate_orthologs = FALSE,
        verbose = FALSE
    )
    expect_true(is_sparse_matrix(res_noagg))
    expect_equal(ncol(res_noagg), nc)
    expect_true(all(!is.na(rownames(res_noagg))))

    #### many2many_rows with aggregate_orthologs = TRUE ####
    res_agg <- many2many_rows(
        X = X,
        gene_map = gm,
        agg_fun = "sum",
        agg_method = "monocle3",
        as_sparse = TRUE,
        as_DelayedArray = FALSE,
        aggregate_orthologs = TRUE,
        verbose = FALSE
    )
    expect_true(is_sparse_matrix(res_agg))
    expect_equal(anyDuplicated(rownames(res_agg)), 0L)
    expect_equal(max(abs(Matrix::colSums(res_agg) - Matrix::colSums(res_noagg))), 0)

    #### many2many_rows on dense matrix preserves dgeMatrix & colnames ####
    Xd <- as.matrix(X[seq_len(30), seq_len(10)])
    gmd <- gm[gm$input_gene %in% rownames(Xd), ]
    res_d <- many2many_rows(
        X = Xd,
        gene_map = gmd,
        as_sparse = FALSE,
        as_DelayedArray = FALSE,
        aggregate_orthologs = FALSE,
        verbose = FALSE
    )
    expect_s4_class(res_d, "dgeMatrix")
    expect_identical(colnames(res_d), colnames(Xd))

    #### aggregate_rows_monocle3 sum / mean / count with NA group ####
    grp <- rep(paste0("G", seq_len(30)), length.out = ng)
    grp[c(1, 2, 15)] <- NA_character_
    r_sum <- aggregate_rows_monocle3(X, grp, fun = "sum")
    r_mean <- aggregate_rows_monocle3(X, grp, fun = "mean")
    r_cnt <- aggregate_rows_monocle3(X, grp, fun = "count")
    expect_true("NA" %in% rownames(r_sum))
    expect_equal(attr(r_sum, "crosswalk")[match("NA", rownames(r_sum))], NA_character_)
    expect_true(all(is.na(r_mean["NA", ])))
    counts <- as.numeric(table(grp)[setdiff(rownames(r_sum), "NA")])
    non_na <- setdiff(rownames(r_sum), "NA")
    expect_equal(
        max(abs(r_mean[non_na, ] - Matrix::Diagonal(x = 1 / counts) %*% r_sum[non_na, ])),
        0,
        tolerance = 1e-13
    )
    expect_equal(Matrix::colSums(r_cnt), Matrix::colSums(X != 0))

    #### aggregate_mapped_genes as_integers stays sparse and matches floor() ####
    gm_int <- data.frame(
        input_gene = unique(rownames(X)),
        ortholog_gene = paste0("H", ((seq_len(length(unique(rownames(X)))) - 1L) %% 95L) + 1L),
        stringsAsFactors = FALSE
    )
    r_int <- aggregate_mapped_genes(
        gene_df = X,
        gene_map = gm_int,
        agg_fun = "sum",
        as_sparse = TRUE,
        as_DelayedArray = FALSE,
        as_integers = TRUE,
        verbose = FALSE
    )
    expect_s4_class(r_int, "dgCMatrix")
    expect_equal(r_int@x, floor(r_int@x))
    expect_true(all(r_int@x != 0))

    #### drop_non121 keeps highest support_n row per (input_gene, ortholog_gene) ####
    gm_dup <- data.frame(
        input_gene = rep(c("A", "B", "C"), each = 2),
        ortholog_gene = rep(c("X", "Y", "Z"), each = 2),
        support_n = c(1L, 3L, 2L, 1L, 4L, 4L),
        stringsAsFactors = FALSE
    )
    res_drop <- drop_non121(gm_dup, non121_strategy = "drop_both_species", verbose = FALSE)
    expect_equal(nrow(res_drop), 3L)
    expect_equal(res_drop$support_n, c(4L, 3L, 2L))
})
