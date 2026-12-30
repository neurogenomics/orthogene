#' Aggregate rows: monocle3
#' 
#' @param x Input matrix.
#' @param groupings Gene groups of the same length as \code{nrow(X)}.
#' @param form Formula.
#' @param fun Aggregation function.
#' @param na.action Na action.
#' @returns Aggregated matrix.
#' 
#' @keywords internal
#' @importFrom methods is
#' @importFrom Matrix Matrix t
#' @importFrom stats as.formula
#' @importFrom magrittr extract
#' @source 
#' \code{ 
#' x <- Matrix::rsparsematrix(nrow = 1000, ncol = 2000, density = .10)
#' groupings <- rep(c("A","B"),nrow(x)/2)
#' X2 <- orthogene:::aggregate_rows_monocle3(x = x, groupings=groupings)
#' }
aggregate_rows_monocle3 <- function(x,
                                    groupings = NULL,
                                    form = NULL,
                                    fun = "sum",
                                    na.action = stats::na.omit) {
    if (!methods::is(x, "Matrix")) {
        x <- Matrix::Matrix(as.matrix(x), sparse = TRUE)
    }
    if (fun == "count") {
        x <- x != 0
    }
    if (is.null(form)) {
        grp_fac <- as.factor(groupings)
        ## Match dMcast(factor.nas = TRUE): NA entries become an explicit "NA"
        ## level in both na.omit and na.pass paths (callers filter "NA" later).
        if (anyNA(grp_fac)) {
            lvls <- c(levels(grp_fac), "NA")
            grp_int <- as.integer(grp_fac)
            grp_int[is.na(grp_int)] <- length(lvls)
            valid <- seq_along(grp_int)
        } else {
            lvls <- levels(grp_fac)
            grp_int <- as.integer(grp_fac)
            valid <- which(!is.na(grp_int))
        }
        n_grp <- length(lvls)
        mapping_t <- Matrix::sparseMatrix(
            i = grp_int[valid],
            j = valid,
            x = rep.int(1, length(valid)),
            dims = c(n_grp, nrow(x)),
            dimnames = list(lvls, NULL)
        )
        result <- mapping_t %*% x
        if (fun == "mean") {
            counts <- as.numeric(table(groupings)[lvls])
            bad_rows <- which(is.na(counts) | counts == 0)
            good_rows <- which(!is.na(counts) & counts > 0)
            if (length(good_rows) > 0L) {
                inv_c <- rep.int(1, n_grp)
                inv_c[good_rows] <- 1 / counts[good_rows]
                result <- Matrix::Diagonal(x = inv_c) %*% result
                rownames(result) <- lvls
            }
            if (length(bad_rows) > 0L) {
                result[bad_rows, ] <- NA_real_
            }
        }
        attr(result, "crosswalk") <- magrittr::extract(groupings, match(
            rownames(result),
            grp_fac
        ))
        return(result)
    }
    groupings2 <- data.frame(A = as.factor(groupings))
    form <- stats::as.formula(form)
    mapping <- dMcast(data = groupings2, 
                      formula = form, 
                      na.action = na.action)
    colnames(mapping) <- substring(colnames(mapping), 2)
    ### This step throws an error when gene mappings are 1:many or many:many.
    result <- Matrix::t(mapping) %*% x
    if (fun == "mean") {
        counts <- as.numeric(table(groupings)[rownames(result)])
        result <- Matrix::Diagonal(x = 1 / counts) %*% result
    }
    attr(result, "crosswalk") <- magrittr::extract(groupings, match(
        rownames(result),
        groupings2$A
    ))
    return(result)
}
