#' Assign Significance Letters to Ordered Means
#'
#' Implements the letter-assignment algorithm for mean separation tests (DMRT,
#' Tukey, etc.). Means that are not significantly different share a letter.
#' Two means share a letter if, and only if, they are not significantly different.
#'
#' @param sorted_means Named numeric vector of means **sorted in decreasing
#'   order**. Names are the treatment labels.
#' @param critical_ranges Named numeric vector of critical range values
#'   \eqn{R_p} for \eqn{p = 2, 3, \ldots, k}. Names must be `"R2"`, `"R3"`,
#'   …, `"Rk"`. Produced by [dmrt()].
#'
#' @return A character vector of significance letters, same length and names as
#'   `sorted_means`.
#'
#' @details
#' Two means that span \eqn{p} ordered means differ significantly if their range
#' is at least \eqn{R_p}. A pair that lies inside a wider group without a
#' significant range is not declared different (Duncan's rule). The letters are
#' then found by [assign_letters_from_matrix()].
#'
#' @examples
#' means_sorted <- c(A = 14.8, C = 12.5, D = 11.0, B = 10.2)
#' cr <- c(R2 = 2.1, R3 = 2.3, R4 = 2.4)
#' assign_letters(means_sorted, cr)
#'
#' @export
assign_letters <- function(sorted_means, critical_ranges) {
  k <- length(sorted_means)
  if (k == 0) return(character(0))

  trmt_names <- names(sorted_means)
  if (is.null(trmt_names)) trmt_names <- paste0("T", seq_len(k))
  if (k == 1) return(stats::setNames("a", trmt_names))

  sig_mat <- matrix(FALSE, k, k)
  # From the widest range to the narrowest, so that wider groups come first
  for (p in seq(k, 2)) {
    r_name <- paste0("R", p)
    r_p <- if (r_name %in% names(critical_ranges)) {
      critical_ranges[[r_name]]
    } else {
      critical_ranges[[length(critical_ranges)]]  # use largest available
    }
    for (i in seq_len(k - p + 1L)) {
      j <- i + p - 1L
      wider <- c(if (i > 1L) sig_mat[i - 1L, j], if (j < k) sig_mat[i, j + 1L])
      inside_group <- length(wider) > 0L && !all(wider)
      sig_mat[i, j] <- !inside_group && sorted_means[i] - sorted_means[j] >= r_p
      sig_mat[j, i] <- sig_mat[i, j]
    }
  }
  stats::setNames(.letters_from_pairs(sig_mat), trmt_names)
}

# Letter display by insertion and absorption (Piepho 2004). Rows of `sig_mat`
# are ordered means. Two rows of the result share a letter if, and only if,
# sig_mat is FALSE for them. Works for any pattern, also for unequal replication.
.letters_from_pairs <- function(sig_mat) {
  k <- nrow(sig_mat)
  sig_mat[is.na(sig_mat)] <- FALSE
  groups <- list(rep(TRUE, k))
  for (j in seq_len(k)[-1L]) {
    for (i in seq_len(j - 1L)) {
      if (!sig_mat[i, j]) next
      both <- vapply(groups, function(g) g[i] && g[j], logical(1))
      if (!any(both)) next
      # Split every group that holds both means ...
      new <- unlist(lapply(groups[both], function(g) {
        list(replace(g, i, FALSE), replace(g, j, FALSE))
      }), recursive = FALSE)
      groups <- c(groups[!both], new)
      # ... and drop the groups that lie inside another one
      keep <- rep(TRUE, length(groups))
      for (a in seq_along(groups)) {
        for (b in seq_along(groups)) {
          if (a != b && keep[a] && keep[b] && all(groups[[b]][groups[[a]]])) {
            keep[a] <- FALSE
          }
        }
      }
      groups <- groups[keep]
    }
  }
  first <- vapply(groups, function(g) which(g)[1L], integer(1))
  last <- vapply(groups, function(g) max(which(g)), integer(1))
  groups <- groups[order(first, last)]
  symbols <- c(letters, LETTERS, paste0(rep(letters, 9L), rep(1:9, each = 26L)))
  vapply(seq_len(k), function(i) {
    paste(symbols[which(vapply(groups, `[`, logical(1), i))], collapse = "")
  }, character(1))
}

#' Assign Letters from a Significance Matrix
#'
#' Alternative letter-assignment entry point used internally by Tukey HSD.
#' Given a matrix where `sig_mat[i, j] = TRUE` means treatments `i` and `j`
#' are significantly different, produces a letter vector. Two treatments share a
#' letter if, and only if, they are not significantly different.
#'
#' @param sorted_names Character vector of treatment names (sorted by mean,
#'   decreasing).
#' @param sig_mat Logical matrix (k x k) of significance indicators, with row
#'   and column names equal to `sorted_names`.
#'
#' @return A named character vector of significance letters.
#'
#' @references Piepho, H.-P. (2004). An algorithm for a letter-based
#'   representation of all-pairwise comparisons. *Journal of Computational and
#'   Graphical Statistics*, 13(2), 456-466.
#'
#' @keywords internal
#' @export
assign_letters_from_matrix <- function(sorted_names, sig_mat) {
  k <- length(sorted_names)
  if (k == 0) return(character(0))
  if (k == 1) return(stats::setNames("a", sorted_names))
  if (!is.null(rownames(sig_mat)) && all(sorted_names %in% rownames(sig_mat))) {
    sig_mat <- sig_mat[sorted_names, sorted_names]
  }
  stats::setNames(.letters_from_pairs(sig_mat), sorted_names)
}

#' Validate Orthogonality of a Contrast Matrix
#'
#' Checks whether the rows of a contrast matrix satisfy the two conditions for
#' orthogonality: (1) each row sums to zero, and (2) the inner product of any
#' two distinct rows is zero.
#'
#' @param contrast_matrix A numeric matrix with one contrast per row.
#' @param tol Numerical tolerance for zero-checking (default `1e-8`).
#'
#' @return A single logical value: `TRUE` if all conditions are met, `FALSE`
#'   otherwise. Diagnostic messages are printed via `message()`.
#'
#' @examples
#' cmat <- rbind(
#'   c( 1,  1, -1, -1),
#'   c( 1, -1,  0,  0),
#'   c( 0,  0,  1, -1)
#' )
#' validate_contrasts(cmat)
#'
#' # Non-orthogonal example
#' bad <- rbind(c(1, -1, 0), c(1, 0, -1))
#' validate_contrasts(bad)
#'
#' @export
validate_contrasts <- function(contrast_matrix, tol = 1e-8) {
  if (!is.matrix(contrast_matrix)) {
    contrast_matrix <- as.matrix(contrast_matrix)
  }
  nr <- nrow(contrast_matrix)
  all_ok <- TRUE

  # Check row sums = 0
  row_sums <- rowSums(contrast_matrix)
  bad_rows <- which(abs(row_sums) > tol)
  if (length(bad_rows) > 0) {
    message(sprintf(
      "Row(s) %s do not sum to zero (sums: %s).",
      paste(bad_rows, collapse = ", "),
      paste(round(row_sums[bad_rows], 6), collapse = ", ")
    ))
    all_ok <- FALSE
  }

  # Check pairwise inner products = 0
  if (nr > 1) {
    for (i in seq_len(nr - 1)) {
      for (j in seq(i + 1, nr)) {
        ip <- sum(contrast_matrix[i, ] * contrast_matrix[j, ])
        if (abs(ip) > tol) {
          message(sprintf(
            "Rows %d and %d are not orthogonal (inner product = %.6f).", i, j, ip
          ))
          all_ok <- FALSE
        }
      }
    }
  }

  all_ok
}

# ---------------------------------------------------------------------------

#' Format Contrast Output for Display
#'
#' Converts a `contrast_result` object into a neatly formatted character
#' string suitable for inclusion in reports or vignettes.
#'
#' @param contrast_result A `contrast_result` object from [test_contrasts()].
#' @param digits Integer; number of decimal places (default `4`).
#' @param alpha Significance level for marking significance (default `0.05`).
#'
#' @return A character string (invisibly) with a formatted table. The string
#'   is also printed to the console.
#'
#' @examples
#' set.seed(7)
#' dat <- data.frame(
#'   y = c(rnorm(4, 10), rnorm(4, 12), rnorm(4, 14), rnorm(4, 11)),
#'   trt = factor(rep(c("A", "B", "C", "D"), each = 4))
#' )
#' fit <- aov(y ~ trt, data = dat)
#' cmat <- rbind(
#'   "A+B vs C+D" = c( 1,  1, -1, -1),
#'   "A vs B"     = c( 1, -1,  0,  0),
#'   "C vs D"     = c( 0,  0,  1, -1)
#' )
#' res <- test_contrasts(fit, cmat)
#' format_contrast_output(res)
#'
#' @export
format_contrast_output <- function(contrast_result, digits = 4, alpha = 0.05) {
  if (!inherits(contrast_result, "contrast_result")) {
    stop("`contrast_result` must be a `contrast_result` object.")
  }

  df <- contrast_result$contrasts
  df$sig <- ifelse(df$p_value < alpha, "*", " ")

  header <- sprintf("%-20s %10s %4s %10s %10s %4s\n",
                    "Contrast", "SS", "df", "F", "p-value", "Sig")
  sep_line <- paste(rep("-", nchar(header) - 1), collapse = "")

  rows <- apply(df, 1, function(r) {
    sprintf("%-20s %10.4f %4s %10.4f %10.4f %4s",
            r["contrast"],
            as.numeric(r["SS"]),
            r["df"],
            as.numeric(r["F_value"]),
            as.numeric(r["p_value"]),
            r["sig"])
  })

  out <- paste0(
    "\nOrthogonal Contrasts\n",
    sep_line, "\n",
    header,
    sep_line, "\n",
    paste(rows, collapse = "\n"), "\n",
    sep_line, "\n",
    sprintf("Orthogonal: %s\n", contrast_result$orthogonal)
  )

  cat(out)
  invisible(out)
}

# ---------------------------------------------------------------------------
# Internal utility: p-value formatting
# ---------------------------------------------------------------------------

#' Format p-value for display
#' @param p Numeric p-value.
#' @param digits Integer digits.
#' @noRd
.fmt_pval <- function(p, digits = 4) {
  threshold <- 10^(-digits)
  ifelse(p < threshold, paste0("< ", threshold), round(p, digits))
}
