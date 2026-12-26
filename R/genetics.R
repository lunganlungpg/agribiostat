# Module 3 -- Breeding & Genetics Analytics
#
# Implements Steps 25-33 of the agristat package:
#   Step 25 : design_alpha_lattice(), design_incomplete_block()
#   Step 26 : design_augmented()
#   Step 27 : analyze_gxe()
#   Step 28 : fit_ammi(), plot_ammi_biplot()
#   Step 29 : calc_heritability()
#   Step 30 : prepare_qtl_data(), plot_qtl_map()
#   Step 31 : run_basic_gwas(), plot_manhattan(), plot_qq_gwas()
#   S3 methods for all genetics classes

# ============================================================================
# Step 25: Incomplete Block Designs
# ============================================================================

#' Generate an Alpha-Lattice (Resolvable Incomplete Block) Design
#'
#' Constructs an alpha-lattice field design suitable for large trials with
#' many genotypes (typically > 100).  The design is resolvable: each
#' replicate contains every genotype exactly once, distributed across
#' incomplete blocks of equal size.
#'
#' An alpha design is a resolvable incomplete block design built from a small
#' generating array, so that any two genotypes share a block as evenly as
#' possible. If `replicates` and `block_size` are not larger than the number of
#' blocks per replicate, two genotypes usually meet once or never. Here:
#' \itemize{
#'   \item \eqn{v} = number of genotypes,
#'   \item \eqn{k} = block size (must divide \eqn{v}),
#'   \item \eqn{r} = number of replicates,
#'   \item blocks per replicate = \eqn{v / k}.
#' }
#'
#' @param num_genotypes Integer.  Total number of genotypes to evaluate
#'   (>= 4).
#' @param block_size Integer.  Number of plots per incomplete block.
#'   Must divide `num_genotypes` evenly.
#' @param replicates Integer.  Number of complete replicates (>= 2).
#' @param seed Integer or `NULL`.  Random seed for reproducibility.
#'
#' @return A [data.frame()] with columns:
#'   \describe{
#'     \item{rep}{Replicate number (integer).}
#'     \item{block}{Incomplete block number within replicate (integer).}
#'     \item{plot_id}{Sequential plot identifier across the whole trial.}
#'     \item{genotype}{Genotype label (character, "G001", "G002", ...).}
#'   }
#'   The attribute `"concurrence"` holds the smallest and the largest number of
#'   blocks that two genotypes share.
#'
#' @references
#' Patterson, H. D., & Williams, E. R. (1976). A new class of resolvable
#' incomplete block designs. *Biometrika*, 63(1), 83--92.
#'
#' @seealso [design_incomplete_block()], [design_augmented()]
#'
#' @examples
#' # 20 genotypes, block size 4, 3 replicates
#' d <- design_alpha_lattice(20L, 4L, 3L, seed = 42L)
#' head(d)
#' nrow(d) # 20 * 3 = 60
#'
#' @export
design_alpha_lattice <- function(num_genotypes, block_size, replicates,
                                 seed = NULL) {
  if (!.is_whole_number(num_genotypes) || num_genotypes < 4L)
    rlang::abort("`num_genotypes` must be an integer >= 4.")
  if (!.is_whole_number(block_size) || block_size < 2L)
    rlang::abort("`block_size` must be an integer >= 2.")
  if (num_genotypes %% block_size != 0L)
    rlang::abort("`block_size` must divide `num_genotypes` evenly.")
  if (!.is_whole_number(replicates) || replicates < 2L)
    rlang::abort("`replicates` must be an integer >= 2.")

  if (!is.null(seed)) set.seed(seed)

  num_genotypes  <- as.integer(num_genotypes)
  block_size     <- as.integer(block_size)
  replicates     <- as.integer(replicates)
  blocks_per_rep <- num_genotypes %/% block_size
  geno_labels    <- sample(sprintf("G%03d", seq_len(num_genotypes)))
  array          <- .alpha_array(block_size, replicates, blocks_per_rep)

  # Genotype (i, u) goes to block u + array[i, r] of replicate r. Then the
  # order of the blocks and of the plots within each block is randomised.
  parts <- lapply(seq_len(replicates), function(r) {
    block <- as.vector(outer(array[, r], seq_len(blocks_per_rep) - 1L, "+")) %% blocks_per_rep
    block <- sample.int(blocks_per_rep)[block + 1L]
    ord   <- order(block, stats::runif(num_genotypes))
    data.frame(rep = r, block = block[ord], genotype = geno_labels[ord],
               stringsAsFactors = FALSE)
  })
  out         <- do.call(rbind, parts)
  out$plot_id <- seq_len(nrow(out))
  out         <- out[, c("rep", "block", "plot_id", "genotype")]
  attr(out, "concurrence") <- .concurrence_range(paste(out$rep, out$block), out$genotype)
  out
}

# Generating array of an alpha design: k rows, r columns, numbers modulo s.
# Two rows whose differences are all distinct give concurrences 0 and 1.
.alpha_array <- function(k, r, s, tries = 200L) {
  best <- NULL
  best_repeats <- Inf
  for (t in seq_len(tries)) {
    a <- matrix(0L, k, r)
    repeats <- 0L
    for (i in seq_len(k)[-1L]) {
      for (j in seq_len(r)[-1L]) {
        above <- seq_len(i - 1L)
        cost <- vapply(seq_len(s) - 1L, function(x) {
          now    <- (x - a[above, j]) %% s
          before <- (a[i, seq_len(j - 1L)] - t(a[above, seq_len(j - 1L), drop = FALSE])) %% s
          sum(t(before) == now)
        }, numeric(1))
        choice  <- which(cost == min(cost))
        a[i, j] <- choice[sample.int(length(choice), 1L)] - 1L
        repeats <- repeats + min(cost)
      }
    }
    if (repeats < best_repeats) {
      best <- a
      best_repeats <- repeats
    }
    if (repeats == 0) break
  }
  best
}

# Smallest and largest number of blocks shared by two genotypes
.concurrence_range <- function(block, genotype) {
  incidence <- table(block, genotype)
  shared    <- crossprod(incidence)
  range(shared[upper.tri(shared)])
}

#' Generate an Incomplete Block Design, Balanced Where Possible (BIBD)
#'
#' Creates an incomplete block design for a user-supplied vector of genotype
#' names, balanced (BIBD) if the numbers allow it and a design is found.  In a BIBD every pair of treatments appears
#' together in the same block the same number of times (\eqn{\lambda}
#' times).
#'
#' @param genotypes Character vector of genotype names.
#' @param block_size Integer.  Number of plots per block (\eqn{k}).
#'   Must be < `length(genotypes)`.
#' @param replicates Integer.  Number of times each genotype appears
#'   across all blocks (\eqn{r}).
#' @param seed Integer or `NULL`.  Random seed for reproducibility.
#'
#' @return An S3 object of class `field_design` with components:
#'   \describe{
#'     \item{layout}{Data frame with columns `block`, `plot_id`, `genotype`.}
#'     \item{design_type}{`"BIBD"`, or `"IBD"` if the design is not balanced.}
#'     \item{parameters}{Named list with `v`, `k`, `r`, `b`, `lambda` and
#'       `concurrence`, the smallest and largest number of blocks shared by two
#'       genotypes.}
#'     \item{seed}{The seed used.}
#'   }
#'
#' @details
#' A BIBD needs a whole number \eqn{\lambda = r(k-1)/(v-1)}. The function looks
#' for a cyclic design, an affine plane or all combinations, and otherwise
#' improves a design by exchanging genotypes between blocks. No genotype is ever
#' twice in one block. If no balanced design exists or is found, the most even
#' design is returned with a message, and `design_type` is `"IBD"`.
#'
#' @references
#' Cochran, W. G., & Cox, G. M. (1957). *Experimental Designs* (2nd ed.).
#' Wiley.
#'
#' @seealso [design_alpha_lattice()], [design_augmented()]
#'
#' @examples
#' genos <- paste0("G", 1:7)
#' d <- design_incomplete_block(genos, block_size = 3L, replicates = 3L,
#'                              seed = 1L)
#' d$layout
#'
#' @export
design_incomplete_block <- function(genotypes, block_size, replicates,
                                    seed = NULL) {
  if (!is.character(genotypes) || length(genotypes) < 2L)
    rlang::abort("`genotypes` must be a character vector of length >= 2.")
  if (!.is_whole_number(block_size) || block_size < 2L)
    rlang::abort("`block_size` must be an integer >= 2.")
  if (block_size >= length(genotypes))
    rlang::abort("`block_size` must be less than `length(genotypes)`.")
  if (!.is_whole_number(replicates) || replicates < 1L)
    rlang::abort("`replicates` must be a positive integer.")

  if (!is.null(seed)) set.seed(seed)

  v      <- length(genotypes)
  k      <- as.integer(block_size)
  r      <- as.integer(replicates)
  b_real <- v * r / k
  if (abs(b_real - round(b_real)) > 1e-9)
    rlang::abort(
      "v * replicates / block_size must be an integer for a valid BIBD."
    )
  b <- as.integer(round(b_real))

  if (anyDuplicated(genotypes))
    rlang::abort("`genotypes` must not contain duplicates.")

  blocks  <- .incomplete_blocks(v, k, r, b)
  labels  <- sample(genotypes)
  blocks  <- blocks[sample.int(b), , drop = FALSE]
  gen_vec <- as.vector(apply(blocks, 1L, function(x) labels[x[sample.int(k)]]))
  blk_vec  <- rep(seq_len(b), each = k)
  plot_vec <- seq_len(b * k)

  concurrence <- .concurrence_range(blk_vec, gen_vec)
  balanced    <- concurrence[1L] == concurrence[2L]
  if (!balanced) {
    rlang::inform(sprintf(
      "Not balanced: two genotypes share %d to %d blocks (lambda would be %.2f).",
      concurrence[1L], concurrence[2L], r * (k - 1L) / (v - 1L)
    ))
  }

  layout <- data.frame(
    block    = blk_vec,
    plot_id  = plot_vec,
    genotype = gen_vec,
    stringsAsFactors = FALSE
  )

  structure(
    list(
      layout      = layout,
      design_type = if (balanced) "BIBD" else "IBD",
      parameters  = list(v = v, k = k, r = r, b = b,
                         lambda = r * (k - 1L) / (v - 1L),
                         concurrence = concurrence),
      seed        = seed
    ),
    class = c("field_design", "list")
  )
}

# ============================================================================
# Step 26: Augmented Design Generator
# ============================================================================

# Blocks (rows) of numbers 1..v, as balanced as possible
.incomplete_blocks <- function(v, k, r, b) {
  lambda  <- r * (k - 1L) / (v - 1L)
  whole   <- abs(lambda - round(lambda)) < 1e-9
  if (whole) {
    n_all <- choose(v, k)
    if (n_all <= 1000 && b %% n_all == 0) {
      all <- t(utils::combn(v, k))
      return(all[rep(seq_len(n_all), b %/% n_all), , drop = FALSE])
    }
    if (r %% k == 0L) {
      cyclic <- .cyclic_blocks(v, k, r %/% k, round(lambda))
      if (!is.null(cyclic)) return(cyclic)
    }
    if (r %% k == 1L && v %% k == 0L && round(lambda) == 1 && v != k^2) {
      cyclic <- .cyclic_blocks(v, k, r %/% k, 1, short = TRUE)
      if (!is.null(cyclic)) return(cyclic)
    }
    plane <- k * (k + 1L)
    if (v == k^2 && b %% plane == 0L && k %in% c(2L, 3L, 4L, 5L, 7L, 11L, 13L)) {
      return(do.call(rbind, rep(list(.affine_plane(k)), b %/% plane)))
    }
  }
  .exchange_blocks(v, k, r, b, if (whole) round(lambda) else NULL)
}

# n starting blocks whose differences modulo v cover every number lambda times.
# With `short`, the block 0, v/k, 2v/k, ... is added; it repeats after v/k steps.
.cyclic_blocks <- function(v, k, n, lambda, short = FALSE, tries = 3000L) {
  step <- v %/% k
  for (t in seq_len(tries)) {
    count  <- integer(v)
    if (short) count[seq_len(k - 1L) * step + 1L] <- 1L
    starts <- matrix(0L, n, k)
    ok <- TRUE
    for (i in seq_len(n)) {
      block <- 0L
      while (ok && length(block) < k) {
        free <- setdiff(seq_len(v - 1L), block)
        ok <- FALSE
        for (x in free[sample.int(length(free))]) {
          d <- c(x - block, block - x) %% v
          if (all(count[d + 1L] + tabulate(d + 1L, v)[d + 1L] <= lambda)) {
            count <- count + tabulate(d + 1L, v)
            block <- c(block, x)
            ok <- TRUE
            break
          }
        }
      }
      if (!ok) break
      starts[i, ] <- block
    }
    if (ok) {
      shifts <- rep(seq_len(v) - 1L, each = n)
      full <- (starts[rep(seq_len(n), v), , drop = FALSE] + shifts) %% v + 1L
      if (!short) return(full)
      return(rbind(full, outer(seq_len(step), (seq_len(k) - 1L) * step, "+")))
    }
  }
  NULL
}

# The k * (k + 1) lines of a k x k grid, for a prime number k or for k = 4
.affine_plane <- function(k) {
  x <- rep(seq_len(k) - 1L, k)
  y <- rep(seq_len(k) - 1L, each = k)
  slopes <- lapply(seq_len(k) - 1L, function(m) {
    if (k != 4L) return((y - m * x) %% k)
    # field with four elements: sum by exclusive or, product from its table
    times <- rbind(c(0L, 0L, 0L, 0L), 0:3, c(0L, 2L, 3L, 1L), c(0L, 3L, 1L, 2L))
    bitwXor(y, times[m + 1L, x + 1L])
  })
  lines  <- c(list(x), slopes)
  do.call(rbind, lapply(lines, function(l) t(vapply(seq_len(k) - 1L, function(i) {
    which(l == i)
  }, integer(k)))))
}

# Even out the concurrences by swapping two genotypes of two blocks
.exchange_blocks <- function(v, k, r, b, lambda, steps = 40000L) {
  blocks <- matrix(rep(seq_len(v), r), b, k, byrow = TRUE)  # no block repeats a number
  shared <- crossprod(table(rep(seq_len(b), k), factor(blocks, seq_len(v))))
  shared <- matrix(as.integer(shared), v, v)
  diag(shared) <- 0L
  best   <- blocks
  value  <- best_value <- sum(shared^2) / 2
  target <- if (is.null(lambda)) -Inf else choose(v, 2) * lambda^2
  for (t in seq_len(steps)) {
    if (value <= target) break
    two <- sample.int(b, 2L)
    at  <- sample.int(k, 2L, replace = TRUE)
    g1  <- blocks[two[1L], at[1L]]
    g2  <- blocks[two[2L], at[2L]]
    if (g1 %in% blocks[two[2L], ] || g2 %in% blocks[two[1L], ]) next
    m1 <- blocks[two[1L], -at[1L]]
    m2 <- blocks[two[2L], -at[2L]]
    common <- intersect(m1, m2)  # these gain one partner and lose the other
    o1 <- setdiff(m1, common)
    o2 <- setdiff(m2, common)
    change <- sum(1 - 2 * shared[g1, o1]) + sum(1 + 2 * shared[g2, o1]) +
      sum(1 - 2 * shared[g2, o2]) + sum(1 + 2 * shared[g1, o2])
    if (change <= 0 || stats::runif(1) < exp(-change / 0.6)) {
      shared[g1, o1] <- shared[o1, g1] <- shared[g1, o1] - 1L
      shared[g2, o1] <- shared[o1, g2] <- shared[g2, o1] + 1L
      shared[g2, o2] <- shared[o2, g2] <- shared[g2, o2] - 1L
      shared[g1, o2] <- shared[o2, g1] <- shared[g1, o2] + 1L
      blocks[two[1L], at[1L]] <- g2
      blocks[two[2L], at[2L]] <- g1
      value <- value + change
      if (value < best_value) {
        best <- blocks
        best_value <- value
      }
    }
  }
  best
}

#' Generate an Augmented Field Design
#'
#' Creates an augmented randomised complete block design suitable for
#' evaluating a large number of unreplicated test lines alongside
#' replicated check genotypes.
#'
#' In an augmented design:
#' \itemize{
#'   \item Each **check** genotype appears in every block (replicated
#'     `replicates_checks` times, i.e., once per block when
#'     `replicates_checks` = number of blocks).
#'   \item Each **test** genotype appears in exactly one block (unreplicated).
#' }
#'
#' Checks and test lines are placed in one random order within each block, and the
#' test lines are spread over the blocks as evenly as their number allows.
#'
#' @param test_genotypes Character vector.  Names of unreplicated test lines.
#' @param check_genotypes Character vector.  Names of replicated check
#'   genotypes (>= 1).
#' @param replicates_checks Integer.  Number of complete blocks.  Each
#'   check genotype appears once per block.
#' @param seed Integer or `NULL`.  Random seed for reproducibility.
#'
#' @return A [data.frame()] with columns:
#'   \describe{
#'     \item{block}{Block number (integer).}
#'     \item{plot_id}{Sequential plot identifier (integer).}
#'     \item{genotype}{Genotype name (character).}
#'     \item{type}{`"check"` or `"test"`.}
#'   }
#'
#' @references
#' Federer, W. T. (1956). Augmented (or Hoonuiaku) designs.
#' *Hawaiian Planters' Record*, 55, 191--208.
#'
#' @seealso [design_alpha_lattice()], [design_incomplete_block()]
#'
#' @examples
#' tests  <- paste0("T", 1:12)
#' checks <- c("Check1", "Check2", "Check3")
#' d <- design_augmented(tests, checks, replicates_checks = 4L, seed = 7L)
#' table(d$type)
#'
#' @export
design_augmented <- function(test_genotypes, check_genotypes,
                             replicates_checks = 2L, seed = NULL) {
  if (!is.character(test_genotypes) || length(test_genotypes) < 1L)
    rlang::abort("`test_genotypes` must be a non-empty character vector.")
  if (!is.character(check_genotypes) || length(check_genotypes) < 1L)
    rlang::abort("`check_genotypes` must be a non-empty character vector.")
  if (!.is_whole_number(replicates_checks) || replicates_checks < 1L)
    rlang::abort("`replicates_checks` must be a positive integer.")
  if (anyDuplicated(c(test_genotypes, check_genotypes)))
    rlang::abort("Every genotype may be named only once, as a test line or as a check.")

  n_blocks <- as.integer(replicates_checks)
  n_test   <- length(test_genotypes)

  if (!is.null(seed)) set.seed(seed)

  # Test lines as evenly over the blocks as possible, the larger blocks at random
  block_of_test <- rep_len(sample.int(n_blocks), n_test)[sample.int(n_test)]

  layout <- data.frame(
    block    = c(rep(seq_len(n_blocks), each = length(check_genotypes)), block_of_test),
    genotype = c(rep(check_genotypes, n_blocks), test_genotypes),
    type     = rep(c("check", "test"), c(n_blocks * length(check_genotypes), n_test)),
    stringsAsFactors = FALSE
  )
  # Checks and test lines share one random order within each block. Checks at the
  # start of every block would measure the edge of the field, not the block.
  layout <- layout[order(layout$block, stats::runif(nrow(layout))), ]
  data.frame(
    block    = layout$block,
    plot_id  = seq_len(nrow(layout)),
    genotype = layout$genotype,
    type     = layout$type,
    stringsAsFactors = FALSE
  )
}

# ============================================================================
# Step 27: GxE Interaction Analyzer
# ============================================================================

# Mean of the response for each genotype (row) and environment (column)
.gxe_means <- function(data, response, genotype, environment) {
  means <- tapply(data[[response]], list(data[[genotype]], data[[environment]]),
                  mean, na.rm = TRUE)
  means[is.nan(means)] <- NA_real_
  means
}

#' Analyse Genotype-by-Environment (GxE) Interaction
#'
#' Fits a multi-environment trial (MET) model and decomposes phenotypic
#' variation into genotype (G), environment (E), and G*E interaction
#' components.  Stability statistics are computed for each genotype.
#'
#' The additive model fitted is:
#' \deqn{y_{ij} = \mu + G_i + E_j + (GE)_{ij} + \varepsilon_{ijk}}
#'
#' Stability is summarised via:
#' \describe{
#'   \item{Environmental Variance (EV)}{Variance of a genotype's mean
#'     across environments.}
#'   \item{GE Interaction}{Row in the two-way interaction matrix.}
#'   \item{Correlation}{Pearson correlation of genotype means across
#'     environments.}
#' }
#'
#' @param data A data frame with at least three columns: genotype,
#'   environment, and the response variable.
#' @param response Character.  Name of the numeric response column.
#' @param genotype Character.  Name of the genotype column
#'   (default `"genotype"`).
#' @param environment Character.  Name of the environment column
#'   (default `"environment"`).
#'
#' @return An S3 object of class `gxe_result` with components:
#'   \describe{
#'     \item{genotype_effects}{Named numeric vector of genotype main effects.}
#'     \item{env_effects}{Named numeric vector of environment main effects.}
#'     \item{interaction_matrix}{Matrix of G*E interaction deviations
#'       (genotypes x environments).}
#'     \item{stability}{Data frame: genotype, env_variance, mean_yield.}
#'     \item{anova_table}{ANOVA table (data frame) from the two-way model. It
#'       has a line for the interaction if there are replicates.}
#'     \item{response}{Name of the response variable.}
#'   }
#'
#' @references
#' Eberhart, S. A., & Russell, W. A. (1966). Stability parameters for
#' comparing varieties. *Crop Science*, 6(1), 36--40.
#'
#' @seealso [fit_ammi()]
#'
#' @examples
#' set.seed(1)
#' df <- expand.grid(genotype = paste0("G", 1:4),
#'                   environment = paste0("E", 1:3),
#'                   stringsAsFactors = FALSE)
#' df$yield <- rnorm(nrow(df), mean = 5, sd = 1)
#' res <- analyze_gxe(df, response = "yield")
#' names(res)
#'
#' @export
analyze_gxe <- function(data, response,
                        genotype    = "genotype",
                        environment = "environment") {
  .validate_data_frame(data)
  .check_column_exists(data, c(genotype, environment, response))

  resp_col <- data[[response]]
  if (!is.numeric(resp_col))
    rlang::abort(sprintf("`%s` must be numeric.", response))

  # Years or trial numbers are labels here, not measurements
  data[[genotype]]    <- factor(data[[genotype]])
  data[[environment]] <- factor(data[[environment]])
  cell_means <- .gxe_means(data, response, genotype, environment)
  genos      <- rownames(cell_means)
  envs       <- colnames(cell_means)
  grand_mean <- mean(cell_means, na.rm = TRUE)

  geno_means   <- rowMeans(cell_means, na.rm = TRUE)
  env_means    <- colMeans(cell_means, na.rm = TRUE)
  geno_effects <- geno_means - grand_mean
  env_effects  <- env_means  - grand_mean

  interaction_matrix <- cell_means - grand_mean -
    outer(geno_effects, rep(1, length(envs))) -
    outer(rep(1, length(genos)), env_effects)

  env_var <- apply(cell_means, 1, stats::var, na.rm = TRUE)
  stability_df <- data.frame(
    genotype     = genos,
    env_variance = env_var,
    mean_yield   = geno_means,
    stringsAsFactors = FALSE
  )

  # Without replicates the interaction is the residual
  filled     <- stats::complete.cases(data[c(response, genotype, environment)])
  replicated <- anyDuplicated(data[filled, c(genotype, environment)]) > 0L
  fit_formula <- stats::as.formula(
    sprintf("`%s` ~ `%s` %s `%s`", response, genotype,
            if (replicated) "*" else "+", environment)
  )
  fit_aov <- tryCatch(
    stats::aov(fit_formula, data = data),
    error = function(e) NULL
  )
  anova_tbl <- if (!is.null(fit_aov))
    as.data.frame(summary(fit_aov)[[1L]])
  else NULL

  structure(
    list(
      genotype_effects   = geno_effects,
      env_effects        = env_effects,
      interaction_matrix = interaction_matrix,
      stability          = stability_df,
      anova_table        = anova_tbl,
      response           = response
    ),
    class = c("gxe_result", "list")
  )
}

#' @export
print.gxe_result <- function(x, ...) {
  cat("GxE Interaction Analysis\n")
  cat("Response:", x$response, "\n")
  cat("Genotypes:", length(x$genotype_effects), "\n")
  cat("Environments:", length(x$env_effects), "\n\n")
  cat("Stability statistics:\n")
  print(x$stability, ...)
  invisible(x)
}

#' @export
summary.gxe_result <- function(object, ...) {
  cat("GxE Interaction Analysis -- Summary\n")
  cat(rep("-", 40L), "\n", sep = "")
  cat("Response:", object$response, "\n")
  cat("Genotypes:", length(object$genotype_effects), "\n")
  cat("Environments:", length(object$env_effects), "\n\n")
  if (!is.null(object$anova_table)) {
    cat("ANOVA Table:\n")
    print(object$anova_table, ...)
  }
  cat("\nG*E Interaction Matrix:\n")
  print(round(object$interaction_matrix, 4L), ...)
  invisible(object)
}

# ============================================================================
# Step 28: AMMI Analysis
# ============================================================================

#' Fit an AMMI (Additive Main Effects and Multiplicative Interaction) Model
#'
#' Decomposes a two-way genotype-by-environment table using the AMMI
#' method: main effects are removed by ANOVA, and the residual interaction
#' matrix is decomposed by Singular Value Decomposition (SVD) to extract
#' principal components (IPCA axes).
#'
#' The AMMI model is:
#' \deqn{y_{ij} = \mu + G_i + E_j + \sum_{n=1}^{N} \lambda_n \gamma_{in}
#'   \delta_{jn} + \varepsilon_{ij}}
#' where \eqn{\lambda_n} are singular values, \eqn{\gamma_{in}} genotype
#' scores, and \eqn{\delta_{jn}} environment loadings.
#'
#' @param data A matrix (genotypes in rows, environments in columns) of
#'   mean trait values, OR a tidy data frame with columns for genotype,
#'   environment, and the response.  Row names of the matrix are genotype
#'   labels; column names are environment labels.
#' @param response Character.  Name of the response column if `data` is a
#'   tidy data frame (ignored if `data` is a matrix).
#' @param genotype Character.  Genotype column name for tidy input
#'   (default `"genotype"`).
#' @param environment Character.  Environment column name for tidy input
#'   (default `"environment"`).
#'
#' @return An S3 object of class `ammi_result` with components:
#'   \describe{
#'     \item{scores}{Matrix of genotype scores (genotypes x IPCA axes).}
#'     \item{loadings}{Matrix of environment loadings (environments x IPCA axes).}
#'     \item{singular_values}{Numeric vector of singular values.}
#'     \item{variance_explained}{Numeric vector of proportion of interaction
#'       variance explained by each IPCA axis.}
#'     \item{genotype_means}{Named vector of genotype means.}
#'     \item{env_means}{Named vector of environment means.}
#'     \item{grand_mean}{Grand mean.}
#'     \item{interaction_matrix}{The residual interaction matrix fed to SVD.}
#'   }
#'
#' @references
#' Gauch, H. G. (1988). Model selection and validation for yield trials
#' with interaction. *Biometrics*, 44(3), 705--715.
#'
#' Zobel, R. W., Wright, M. J., & Gauch, H. G. (1988). Statistical
#' analysis of a yield trial. *Agronomy Journal*, 80(3), 388--393.
#'
#' @seealso [plot_ammi_biplot()], [analyze_gxe()]
#'
#' @examples
#' # Matrix input
#' mat <- matrix(c(10,12,11, 9,14,13, 8,11,10), nrow = 3,
#'               dimnames = list(paste0("G", 1:3), paste0("E", 1:3)))
#' am <- fit_ammi(mat)
#' am$variance_explained
#'
#' # Tidy data frame input
#' set.seed(2)
#' df <- expand.grid(genotype = paste0("G", 1:4),
#'                   environment = paste0("E", 1:3),
#'                   stringsAsFactors = FALSE)
#' df$yield <- rnorm(nrow(df), 5, 1)
#' am2 <- fit_ammi(df, response = "yield")
#'
#' @export
fit_ammi <- function(data, response = "yield",
                     genotype    = "genotype",
                     environment = "environment") {

  if (is.matrix(data)) {
    mat <- data
  } else {
    .validate_data_frame(data)
    .check_column_exists(data, c(genotype, environment, response))
    data[[genotype]]    <- factor(data[[genotype]])
    data[[environment]] <- factor(data[[environment]])
    mat <- .gxe_means(data, response, genotype, environment)
  }
  if (is.null(rownames(mat)))
    rownames(mat) <- paste0("G", seq_len(nrow(mat)))
  if (is.null(colnames(mat)))
    colnames(mat) <- paste0("E", seq_len(ncol(mat)))

  grand_mean <- mean(mat, na.rm = TRUE)
  geno_means <- rowMeans(mat, na.rm = TRUE)
  env_means  <- colMeans(mat, na.rm = TRUE)
  geno_eff   <- geno_means - grand_mean
  env_eff    <- env_means  - grand_mean

  fitted_main <- outer(geno_eff, rep(1, ncol(mat))) +
                 outer(rep(1, nrow(mat)), env_eff) +
                 grand_mean
  interaction <- mat - fitted_main

  int_svd                    <- interaction
  int_svd[is.na(int_svd)]   <- 0
  svd_res                    <- svd(int_svd)
  sv                         <- svd_res$d
  total_var                  <- sum(sv^2)
  var_exp <- if (total_var > 0) sv^2 / total_var else rep(0, length(sv))

  n_axes <- min(nrow(mat) - 1L, ncol(mat) - 1L, length(sv))
  if (n_axes < 1L) n_axes <- length(sv)

  scores   <- svd_res$u[, seq_len(n_axes), drop = FALSE]
  loadings <- svd_res$v[, seq_len(n_axes), drop = FALSE]
  rownames(scores)   <- rownames(mat)
  rownames(loadings) <- colnames(mat)
  axis_names         <- paste0("IPCA", seq_len(n_axes))
  colnames(scores)   <- axis_names
  colnames(loadings) <- axis_names

  structure(
    list(
      scores             = scores,
      loadings           = loadings,
      singular_values    = sv[seq_len(n_axes)],
      variance_explained = var_exp[seq_len(n_axes)],
      genotype_means     = geno_means,
      env_means          = env_means,
      grand_mean         = grand_mean,
      interaction_matrix = interaction
    ),
    class = c("ammi_result", "list")
  )
}

#' @export
print.ammi_result <- function(x, ...) {
  cat("AMMI Analysis\n")
  cat(sprintf("  Genotypes   : %d\n", nrow(x$scores)))
  cat(sprintf("  Environments: %d\n", nrow(x$loadings)))
  cat(sprintf("  IPCA axes   : %d\n", ncol(x$scores)))
  cat("\nVariance explained per IPCA axis:\n")
  pct        <- round(x$variance_explained * 100, 2)
  names(pct) <- colnames(x$scores)
  print(pct, ...)
  invisible(x)
}

#' @export
summary.ammi_result <- function(object, ...) {
  print(object, ...)
  cat("\nGenotype main effects:\n")
  print(round(object$genotype_means - object$grand_mean, 4L), ...)
  cat("\nEnvironment main effects:\n")
  print(round(object$env_means - object$grand_mean, 4L), ...)
  invisible(object)
}

#' AMMI Biplot
#'
#' Produces a ggplot2 biplot of AMMI scores and loadings, showing genotype
#' scores and environment vectors radiating from the origin.
#'
#' @param x An `ammi_result` object returned by [fit_ammi()].
#' @param pc_x Integer.  IPCA axis for the x-axis (default `1L`).
#' @param pc_y Integer.  IPCA axis for the y-axis (default `2L`).
#' @param label_size Numeric.  Text label size (default `3`).
#' @param arrow_length Numeric.  Length multiplier for environment arrows
#'   (default `1`).
#'
#' @return A `ggplot` object.
#'
#' @seealso [fit_ammi()]
#'
#' @examples
#' set.seed(3)
#' df <- expand.grid(genotype     = paste0("G", 1:5),
#'                   environment  = paste0("E", 1:4),
#'                   stringsAsFactors = FALSE)
#' df$yield <- rnorm(nrow(df), 5, 1.5)
#' am <- fit_ammi(df, response = "yield")
#' p  <- plot_ammi_biplot(am)
#' # print(p)  # display in interactive session
#'
#' @export
plot_ammi_biplot <- function(x, pc_x = 1L, pc_y = 2L,
                             label_size = 3, arrow_length = 1) {
  if (!inherits(x, "ammi_result"))
    rlang::abort("`x` must be an `ammi_result` object.")
  n_axes <- ncol(x$scores)
  if (pc_x > n_axes || pc_y > n_axes)
    rlang::abort(sprintf(
      "Requested PC axes (%d, %d) exceed available axes (%d).",
      pc_x, pc_y, n_axes
    ))

  ax_x <- paste0("IPCA", pc_x)
  ax_y <- paste0("IPCA", pc_y)

  geno_df <- data.frame(
    label = rownames(x$scores),
    xval  = x$scores[, ax_x],
    yval  = x$scores[, ax_y],
    type  = "Genotype",
    stringsAsFactors = FALSE
  )

  sv_x <- x$singular_values[pc_x]
  sv_y <- x$singular_values[pc_y]
  env_df <- data.frame(
    label = rownames(x$loadings),
    xval  = x$loadings[, ax_x] * sv_x * arrow_length,
    yval  = x$loadings[, ax_y] * sv_y * arrow_length,
    type  = "Environment",
    stringsAsFactors = FALSE
  )

  pct_x <- round(x$variance_explained[pc_x] * 100, 1)
  pct_y <- round(x$variance_explained[pc_y] * 100, 1)

  ggplot2::ggplot() +
    ggplot2::geom_hline(yintercept = 0, colour = "grey70",
                        linetype = "dashed") +
    ggplot2::geom_vline(xintercept = 0, colour = "grey70",
                        linetype = "dashed") +
    ggplot2::geom_segment(
      data      = env_df,
      ggplot2::aes(x = 0, y = 0, xend = .data$xval, yend = .data$yval,
                   colour = .data$type),
      arrow     = ggplot2::arrow(length = ggplot2::unit(0.25, "cm")),
      linewidth = 0.8
    ) +
    ggplot2::geom_point(
      data = geno_df,
      ggplot2::aes(x = .data$xval, y = .data$yval, colour = .data$type),
      size = 3
    ) +
    ggplot2::geom_text(
      data = rbind(geno_df, env_df),
      ggplot2::aes(x = .data$xval, y = .data$yval,
                   label = .data$label, colour = .data$type),
      size        = label_size,
      vjust       = -0.6,
      show.legend = FALSE
    ) +
    ggplot2::scale_colour_manual(
      values = c("Genotype" = "#1f78b4", "Environment" = "#e31a1c"),
      name   = NULL
    ) +
    ggplot2::labs(
      title = "AMMI Biplot",
      x     = sprintf("%s (%.1f%%)", ax_x, pct_x),
      y     = sprintf("%s (%.1f%%)", ax_y, pct_y)
    ) +
    ggplot2::theme_bw() +
    ggplot2::theme(legend.position = "bottom")
}

# ============================================================================
# Step 29: Heritability Calculators
# ============================================================================

#' Compute Broad- and Narrow-Sense Heritability
#'
#' Estimates broad-sense heritability \eqn{H^2} and, optionally,
#' narrow-sense heritability \eqn{h^2} from a data frame of variance
#' components obtained from a REML fit (e.g., via [lme4::lmer()]).
#'
#' \deqn{H^2 = \frac{V_G}{V_G + V_E}}
#' \deqn{h^2 = \frac{V_A}{V_G + V_E}}
#'
#' Variance components alone do not say how precise they are. The confidence
#' interval therefore needs the size of the trial, `n_genotypes` and `n_rep`. It
#' is the exact interval from the F distribution for a balanced trial in
#' complete blocks (Knapp et al. 1985).
#'
#' @param variance_components A data frame with columns `source` (character)
#'   and `variance` (numeric).  Required sources: `"genotype"` and
#'   `"residual"` (or `"error"`).  Optional: `"additive"`.
#' @param n_boot Integer.  Kept for older code: `0L` leaves out the confidence
#'   intervals. They are exact now and need no bootstrap.
#' @param ci_level Numeric.  Confidence level (default `0.95`).
#' @param seed Not used any more.
#' @param n_genotypes Integer.  Number of genotypes in the trial.
#' @param n_rep Integer.  Number of replicates (complete blocks), at least 2.
#'
#' @return An S3 object of class `heritability_result` with components:
#'   \describe{
#'     \item{H2}{Broad-sense heritability estimate.}
#'     \item{h2}{Narrow-sense heritability estimate (`NA` if additive
#'       variance not provided).}
#'     \item{H2_mean}{Heritability of genotype means over `n_rep` replicates,
#'       \eqn{V_G / (V_G + V_E / r)} (`NA` without `n_rep`).}
#'     \item{ci_H2}{Two-element numeric vector: lower and upper CI for
#'       \eqn{H^2} (`NA` without `n_genotypes` and `n_rep`).}
#'     \item{ci_h2}{Two-element numeric vector for \eqn{h^2}, with
#'       \eqn{V_A / V_G} taken as known (`NA` if not computed).}
#'     \item{variance_components}{The input data frame.}
#'     \item{interpretation}{A character string with a plain-language
#'       summary.}
#'   }
#'
#' @references
#' Falconer, D. S., & Mackay, T. F. C. (1996). *Introduction to
#' Quantitative Genetics* (4th ed.). Longman.
#'
#' Holland, J. B., Nyquist, W. E., & Cervantes-Martinez, C. T. (2003).
#' Estimating and interpreting heritability for plant breeding.
#' *Plant Breeding Reviews*, 22, 9--112.
#'
#' Knapp, S. J., Stroup, W. W., & Ross, W. M. (1985). Exact confidence intervals
#' for heritability on a progeny mean basis. *Crop Science*, 25(1), 192--194.
#'
#' @seealso [analyze_gxe()], [fit_ammi()]
#'
#' @examples
#' vc <- data.frame(
#'   source   = c("genotype", "residual"),
#'   variance = c(2.5, 1.0)
#' )
#' h <- calc_heritability(vc, n_genotypes = 30, n_rep = 3)
#' h$H2  # 0.714...
#' h$ci_H2
#'
#' @export
calc_heritability <- function(variance_components, n_boot = 1000L,
                              ci_level = 0.95, seed = NULL,
                              n_genotypes = NULL, n_rep = NULL) {
  .validate_data_frame(variance_components, "variance_components")
  .check_column_exists(variance_components, c("source", "variance"),
                       "variance_components")

  vc        <- variance_components
  vc$source <- tolower(trimws(vc$source))

  if (!"residual" %in% vc$source && "error" %in% vc$source)
    vc$source[vc$source == "error"] <- "residual"

  .require_source <- function(s) {
    if (!s %in% vc$source)
      rlang::abort(sprintf(
        "`variance_components` must contain a row with source = '%s'.", s
      ))
  }
  .require_source("genotype")
  .require_source("residual")

  v_g <- vc$variance[vc$source == "genotype"][1L]
  v_e <- vc$variance[vc$source == "residual"][1L]
  v_a <- if ("additive" %in% vc$source)
           vc$variance[vc$source == "additive"][1L]
         else NA_real_

  v_p <- v_g + v_e
  H2  <- v_g / v_p
  h2  <- if (!is.na(v_a)) v_a / v_p else NA_real_

  ci_H2   <- NA_real_
  ci_h2   <- NA_real_
  H2_mean <- NA_real_
  if (!is.null(n_rep)) {
    if (!.is_whole_number(n_rep) || n_rep < 2)
      rlang::abort("`n_rep` must be an integer >= 2.")
    H2_mean <- v_g / (v_g + v_e / n_rep)
  }

  if (n_boot > 0L) {
    if (is.null(n_genotypes) || is.null(n_rep)) {
      rlang::inform(paste(
        "No confidence interval: it depends on the size of the trial.",
        "Give `n_genotypes` and `n_rep`."
      ))
    } else {
      if (!.is_whole_number(n_genotypes) || n_genotypes < 2)
        rlang::abort("`n_genotypes` must be an integer >= 2.")
      df_g  <- n_genotypes - 1
      df_e  <- (n_genotypes - 1) * (n_rep - 1)
      ratio <- 1 + n_rep * v_g / v_e  # F = genotype mean square / error mean square
      tail  <- (1 - ci_level) / 2
      f_ci  <- ratio / stats::qf(c(1 - tail, tail), df_g, df_e)
      ci_H2 <- pmax(0, (f_ci - 1) / (f_ci + n_rep - 1))
      if (!is.na(v_a) && v_g > 0) ci_h2 <- pmin(1, ci_H2 * v_a / v_g)
    }
  }

  structure(
    list(
      H2                  = H2,
      h2                  = h2,
      H2_mean             = H2_mean,
      ci_H2               = ci_H2,
      ci_h2               = ci_h2,
      ci_level            = ci_level,
      variance_components = variance_components,
      interpretation      = .interpret_heritability(H2)
    ),
    class = c("heritability_result", "list")
  )
}

.interpret_heritability <- function(H2) {
  if (is.na(H2)) return("Cannot interpret: missing values.")
  if (H2 >= 0.8)
    "High heritability (>= 0.80): trait is strongly genetically controlled."
  else if (H2 >= 0.5)
    "Moderate heritability (0.50-0.79): substantial genetic component."
  else if (H2 >= 0.2)
    "Low heritability (0.20-0.49): environment has large influence."
  else
    "Very low heritability (< 0.20): trait is predominantly environmentally determined."
}

#' @export
print.heritability_result <- function(x, ...) {
  cat("Heritability Estimates\n")
  cat(sprintf("  H^2 (broad-sense)  = %.4f\n", x$H2))
  if (!is.na(x$h2))
    cat(sprintf("  h^2 (narrow-sense) = %.4f\n", x$h2))
  if (!is.null(x$H2_mean) && !is.na(x$H2_mean))
    cat(sprintf("  H^2 (entry means)  = %.4f\n", x$H2_mean))
  if (length(x$ci_H2) > 1L && !anyNA(x$ci_H2))
    cat(sprintf("  %g%% CI for H^2     = [%.4f, %.4f]\n",
                100 * x$ci_level, x$ci_H2[1L], x$ci_H2[2L]))
  cat("\nInterpretation:", x$interpretation, "\n")
  invisible(x)
}

#' @export
summary.heritability_result <- function(object, ...) {
  print(object, ...)
  cat("\nVariance components:\n")
  print(object$variance_components, ...)
  invisible(object)
}

# ============================================================================
# Step 30: QTL Mapping Helpers
# ============================================================================

#' Prepare Data for QTL Mapping
#'
#' Validates and reformats phenotype and marker genotype data for
#' downstream QTL analysis, e.g. with the **qtl** package.
#'
#' Marker coding:
#' \itemize{
#'   \item Numeric (0, 1, 2): AA, Aa, aa.
#'   \item Character (A, H, B): converted to (2, 1, 0).
#' }
#'
#' @param phenotypes A data frame with at minimum one numeric column for
#'   the trait of interest and an `id` column matching row names/IDs in
#'   `marker_genotypes`.
#' @param marker_genotypes A matrix or data frame (individuals in rows,
#'   markers in columns).  Values should be 0/1/2 or A/H/B.
#' @param map_info Optional data frame with columns `marker` and
#'   `chromosome` (and optionally `position`).
#' @param id_col Character.  Name of the individual ID column in
#'   `phenotypes` (default `"id"`).
#'
#' @return A named list with components:
#'   \describe{
#'     \item{phenotypes}{Aligned phenotype data frame.}
#'     \item{genotypes}{Numeric marker matrix (0/1/2 coding).}
#'     \item{map_info}{Map data frame (may be auto-generated).}
#'     \item{n_individuals}{Integer.}
#'     \item{n_markers}{Integer.}
#'     \item{qc_report}{Data frame with per-marker QC statistics.}
#'   }
#'
#' @seealso [plot_qtl_map()], [run_basic_gwas()]
#'
#' @examples
#' set.seed(4)
#' n <- 50L; m <- 10L
#' pheno <- data.frame(id = paste0("ind", seq_len(n)),
#'                     yield = rnorm(n))
#' markers <- matrix(sample(0:2, n * m, replace = TRUE), nrow = n,
#'                   dimnames = list(paste0("ind", seq_len(n)),
#'                                   paste0("M", seq_len(m))))
#' qtl_data <- prepare_qtl_data(pheno, markers)
#' qtl_data$n_markers
#'
#' @export
prepare_qtl_data <- function(phenotypes, marker_genotypes,
                             map_info = NULL, id_col = "id") {
  .validate_data_frame(phenotypes, "phenotypes")
  if (!is.matrix(marker_genotypes) && !is.data.frame(marker_genotypes))
    rlang::abort("`marker_genotypes` must be a matrix or data frame.")

  marker_mat <- as.matrix(marker_genotypes)
  n_ind      <- nrow(marker_mat)
  n_mrk      <- ncol(marker_mat)

  if (is.character(marker_mat)) {
    coding         <- c("A" = 2L, "H" = 1L, "B" = 0L)
    unknown <- setdiff(unique(as.vector(marker_mat)), c(names(coding), NA, "-", "", "NA"))
    if (length(unknown) > 0L)
      rlang::warn(paste0("Marker codes other than A, H and B are read as missing: ",
                         paste(utils::head(unknown, 5L), collapse = ", ")))
    marker_mat_num <- matrix(
      coding[marker_mat],
      nrow      = n_ind,
      dimnames  = dimnames(marker_mat)
    )
    marker_mat <- marker_mat_num
  } else {
    marker_mat <- matrix(
      apply(marker_mat, 2, as.numeric),
      nrow     = n_ind,
      dimnames = dimnames(marker_mat)
    )
  }

  if (id_col %in% names(phenotypes) && !is.null(rownames(marker_mat))) {
    ids        <- as.character(phenotypes[[id_col]])
    common_ids <- intersect(ids, rownames(marker_mat))
    if (length(common_ids) == 0L)
      rlang::abort(
        "No matching IDs between `phenotypes` and `marker_genotypes`."
      )
    # One marker row for each phenotype row, also when an individual was
    # measured more than once
    pheno_aligned  <- phenotypes[ids %in% common_ids, , drop = FALSE]
    marker_aligned <- marker_mat[ids[ids %in% common_ids], , drop = FALSE]
    individuals    <- marker_mat[common_ids, , drop = FALSE]
  } else {
    pheno_aligned  <- phenotypes
    marker_aligned <- marker_mat
    individuals    <- marker_mat
  }

  miss_rate  <- apply(individuals, 2, function(x) mean(is.na(x)))
  # Genotypes count one allele (0, 1, 2)
  allele_freq <- colMeans(individuals, na.rm = TRUE) / 2
  minor_freq  <- pmin(allele_freq, 1 - allele_freq)
  minor_freq[is.nan(minor_freq)] <- NA_real_

  mono <- apply(individuals, 2,
                function(x) length(unique(x[!is.na(x)])) <= 1L)

  qc <- data.frame(
    marker       = colnames(marker_aligned),
    missing_rate = miss_rate,
    minor_af     = minor_freq,
    monomorphic  = mono,
    stringsAsFactors = FALSE
  )

  if (is.null(map_info)) {
    map_info <- data.frame(
      marker     = colnames(marker_aligned),
      chromosome = rep(1L, n_mrk),
      position   = seq_len(n_mrk) * 10.0,
      stringsAsFactors = FALSE
    )
  }

  list(
    phenotypes    = pheno_aligned,
    genotypes     = marker_aligned,
    map_info      = map_info,
    n_individuals = nrow(individuals),
    n_markers     = ncol(marker_aligned),
    qc_report     = qc
  )
}

#' Plot QTL LOD Scan Results
#'
#' Visualises the output of a QTL scan (e.g., `qtl::scanone()`) as a
#' ggplot2 plot, showing LOD scores along the genome with a horizontal
#' significance threshold line.
#'
#' @param scan_result A data frame with columns `chr` (chromosome),
#'   `pos` (cM position), and `lod` (LOD score).  Compatible with the
#'   output of `qtl::scanone()`.
#' @param threshold Numeric.  Genome-wide significance threshold for LOD
#'   scores (default `3.0`).
#' @param trait_name Character.  Title label for the plot
#'   (default `"QTL Scan"`).
#'
#' @return A `ggplot` object.
#'
#' @seealso [prepare_qtl_data()]
#'
#' @examples
#' set.seed(5)
#' scan <- data.frame(
#'   chr = rep(1:3, each = 20L),
#'   pos = rep(seq(0, 95, 5), 3L),
#'   lod = c(rexp(20, 1), rexp(20, 0.5), rexp(20, 1))
#' )
#' p <- plot_qtl_map(scan, threshold = 2.5)
#' # print(p)
#'
#' @export
plot_qtl_map <- function(scan_result, threshold = 3.0,
                         trait_name = "QTL Scan") {
  .validate_data_frame(scan_result, "scan_result")
  .check_column_exists(scan_result, c("chr", "pos", "lod"), "scan_result")

  scan_result$chr <- .chromosome_factor(scan_result$chr)
  chr_levels      <- levels(scan_result$chr)

  chrom_max    <- tapply(scan_result$pos, scan_result$chr, max)
  chrom_offset <- c(0, cumsum(chrom_max[-length(chrom_max)]))
  names(chrom_offset)  <- chr_levels
  scan_result$cum_pos  <- scan_result$pos +
    chrom_offset[as.character(scan_result$chr)]

  chr_mid     <- tapply(scan_result$cum_pos, scan_result$chr, mean)
  n_chr       <- length(chr_levels)
  chr_colours <- rep(c("#2166ac", "#4dac26"), length.out = n_chr)
  names(chr_colours) <- chr_levels

  ggplot2::ggplot(scan_result,
                  ggplot2::aes(x = .data$cum_pos, y = .data$lod,
                               colour = .data$chr)) +
    ggplot2::geom_line(linewidth = 0.6) +
    ggplot2::geom_hline(yintercept = threshold,
                        colour = "red", linetype = "dashed",
                        linewidth = 0.7) +
    ggplot2::scale_colour_manual(values = chr_colours, guide = "none") +
    ggplot2::scale_x_continuous(breaks = chr_mid, labels = chr_levels) +
    ggplot2::labs(
      title = trait_name,
      x     = "Chromosome",
      y     = "LOD score"
    ) +
    ggplot2::theme_bw() +
    ggplot2::theme(panel.grid.minor = ggplot2::element_blank())
}

# ============================================================================
# Step 31: GWAS Pipeline
# ============================================================================

#' Chromosomes as a factor in their natural order: 1, 2, ..., 10, then X, Y, ...
#' A factor keeps the order that it has.
#' @noRd
.chromosome_factor <- function(x) {
  if (is.factor(x)) return(droplevels(x))
  labels <- unique(as.character(x[!is.na(x)]))
  number <- suppressWarnings(as.numeric(sub("^(chr|chromosome)[ _]*", "", labels,
                                            ignore.case = TRUE)))
  factor(x, levels = labels[order(is.na(number), number, labels)])
}

#' Run a Basic GWAS (Genome-Wide Association Study)
#'
#' Performs marker-by-marker association tests between a phenotype vector
#' and a matrix of SNP genotypes (coded 0/1/2).  Supports linear regression
#' for quantitative traits and logistic regression for binary traits.
#'
#' For each SNP \eqn{j}, the model is:
#' \deqn{y = \mu + \beta_j x_j + \varepsilon}
#' where \eqn{x_j \in \{0,1,2\}} is the allele dosage.  P-values are from
#' the Wald test; effect sizes are the regression coefficient
#' \eqn{\hat{\beta}_j}.
#'
#' @param phenotype Numeric vector (quantitative) or integer vector of 0/1
#'   (binary) trait values.  Length must equal `nrow(marker_genotypes)`.
#' @param marker_genotypes Numeric matrix (individuals x SNPs, 0/1/2
#'   coding).  Column names are used as marker IDs.
#' @param marker_positions A data frame with columns `marker`, `chromosome`,
#'   and `position`.  If `NULL`, a default layout is generated.
#' @param trait_type Character.  `"quantitative"` (default) or `"binary"`.
#' @param min_maf Numeric.  Minimum minor allele frequency filter
#'   (default `0.05`).
#'
#' @return An S3 object of class `gwas_result` with components:
#'   \describe{
#'     \item{results}{Data frame: `marker`, `chromosome`, `position`,
#'       `p_value`, `neg_log10_p`, `beta`, `se`, `maf`.}
#'     \item{trait_type}{`"quantitative"` or `"binary"`.}
#'     \item{n_individuals}{Number of individuals analysed.}
#'     \item{n_markers_tested}{Number of SNPs after MAF filter.}
#'     \item{bonferroni_threshold}{Bonferroni-corrected p-value threshold.}
#'   }
#'
#' @references
#' Visscher, P. M., Wray, N. R., Zhang, Q., et al. (2017). 10 years of
#' GWAS discovery: biology, function, and translation.
#' *American Journal of Human Genetics*, 101(1), 5--22.
#'
#' @seealso [plot_manhattan()], [plot_qq_gwas()], [prepare_qtl_data()]
#'
#' @examples
#' set.seed(6)
#' n <- 100L; m <- 50L
#' pheno <- rnorm(n)
#' gmat  <- matrix(sample(0:2, n * m, replace = TRUE,
#'                         prob = c(0.25, 0.5, 0.25)),
#'                 nrow = n,
#'                 dimnames = list(NULL, paste0("SNP", seq_len(m))))
#' pos <- data.frame(marker     = paste0("SNP", seq_len(m)),
#'                   chromosome = rep(1:5, each = 10L),
#'                   position   = rep(seq(1, 100, 10), 5L))
#' g <- run_basic_gwas(pheno, gmat, pos)
#' nrow(g$results)
#'
#' @export
run_basic_gwas <- function(phenotype, marker_genotypes,
                           marker_positions = NULL,
                           trait_type = "quantitative",
                           min_maf    = 0.05) {
  if (!is.numeric(phenotype))
    rlang::abort("`phenotype` must be a numeric vector.")
  if (!is.matrix(marker_genotypes))
    marker_genotypes <- as.matrix(marker_genotypes)
  if (length(phenotype) != nrow(marker_genotypes))
    rlang::abort("`phenotype` length must equal `nrow(marker_genotypes)`.")
  if (!is.numeric(marker_genotypes) ||
      any(marker_genotypes < 0 | marker_genotypes > 2, na.rm = TRUE))
    rlang::abort(paste0(
      "`marker_genotypes` must hold the number of copies of one allele, 0 to 2. ",
      "Markers coded -1, 0, 1 need `+ 1`; letters A, H, B need prepare_qtl_data()."
    ))

  trait_type <- match.arg(trait_type, c("quantitative", "binary"))

  n_ind     <- length(phenotype)
  n_mrk     <- ncol(marker_genotypes)
  mrk_names <- if (!is.null(colnames(marker_genotypes)))
                 colnames(marker_genotypes)
               else paste0("M", seq_len(n_mrk))

  if (is.null(marker_positions)) {
    marker_positions <- data.frame(
      marker     = mrk_names,
      chromosome = rep(1L, n_mrk),
      position   = seq_len(n_mrk) * 1000L,
      stringsAsFactors = FALSE
    )
  }

  results <- vector("list", n_mrk)
  for (j in seq_len(n_mrk)) {
    snp         <- marker_genotypes[, j]
    allele_freq <- mean(snp, na.rm = TRUE) / 2
    maf         <- min(allele_freq, 1 - allele_freq)

    if (is.na(maf) || maf < min_maf) {
      results[[j]] <- data.frame(
        marker  = mrk_names[j],
        p_value = NA_real_,
        beta    = NA_real_,
        se      = NA_real_,
        maf     = maf,
        stringsAsFactors = FALSE
      )
      next
    }

    complete <- !is.na(snp) & !is.na(phenotype)
    y_fit    <- phenotype[complete]
    x_fit    <- snp[complete]

    fit <- tryCatch({
      if (trait_type == "quantitative")
        stats::lm(y_fit ~ x_fit)
      else
        stats::glm(y_fit ~ x_fit,
                   family = stats::binomial(link = "logit"))
    }, error = function(e) NULL)

    if (is.null(fit)) {
      results[[j]] <- data.frame(
        marker  = mrk_names[j], p_value = NA_real_,
        beta    = NA_real_,    se      = NA_real_, maf = maf,
        stringsAsFactors = FALSE
      )
      next
    }

    coef_tbl <- tryCatch(summary(fit)$coefficients, error = function(e) NULL)
    if (is.null(coef_tbl) || nrow(coef_tbl) < 2L) {
      results[[j]] <- data.frame(
        marker  = mrk_names[j], p_value = NA_real_,
        beta    = NA_real_,    se      = NA_real_, maf = maf,
        stringsAsFactors = FALSE
      )
      next
    }

    p_col        <- ncol(coef_tbl)
    results[[j]] <- data.frame(
      marker  = mrk_names[j],
      p_value = coef_tbl[2L, p_col],
      beta    = coef_tbl[2L, 1L],
      se      = coef_tbl[2L, 2L],
      maf     = maf,
      stringsAsFactors = FALSE
    )
  }

  res_df <- do.call(rbind, results)
  res_df <- merge(res_df, marker_positions, by = "marker",
                  all.x = TRUE, sort = FALSE)
  res_df <- res_df[order(.chromosome_factor(res_df$chromosome), res_df$position), ]
  res_df$neg_log10_p <- -log10(res_df$p_value)

  col_order <- c("marker", "chromosome", "position",
                 "p_value", "neg_log10_p", "beta", "se", "maf")
  col_order <- col_order[col_order %in% names(res_df)]
  res_df    <- res_df[, col_order, drop = FALSE]
  rownames(res_df) <- NULL

  n_tested <- sum(!is.na(res_df$p_value))
  bonf     <- 0.05 / max(n_tested, 1L)

  structure(
    list(
      results              = res_df,
      trait_type           = trait_type,
      n_individuals        = n_ind,
      n_markers_tested     = n_tested,
      bonferroni_threshold = bonf
    ),
    class = c("gwas_result", "list")
  )
}

#' @export
print.gwas_result <- function(x, ...) {
  cat("GWAS Result\n")
  cat(sprintf("  Trait type        : %s\n", x$trait_type))
  cat(sprintf("  Individuals       : %d\n", x$n_individuals))
  cat(sprintf("  Markers tested    : %d\n", x$n_markers_tested))
  cat(sprintf("  Bonferroni thresh : %.2e\n", x$bonferroni_threshold))
  top <- utils::head(x$results[order(x$results$p_value, na.last = TRUE), ], 5L)
  cat("\nTop 5 associations:\n")
  print(top, ...)
  invisible(x)
}

#' @export
summary.gwas_result <- function(object, ...) {
  print(object, ...)
  n_sig <- sum(object$results$p_value < object$bonferroni_threshold,
               na.rm = TRUE)
  cat(sprintf("\nSignificant hits (Bonferroni): %d\n", n_sig))
  invisible(object)
}

#' Manhattan Plot for GWAS Results
#'
#' Plots SNP association p-values across the genome, with chromosomes
#' shown in alternating colours and a Bonferroni significance threshold
#' line.
#'
#' @param x A `gwas_result` object returned by [run_basic_gwas()].
#' @param threshold Numeric.  -log10(p) significance threshold line
#'   (default `NULL` uses the Bonferroni threshold stored in `x`).
#' @param suggestive Numeric or `NULL`.  Suggestive threshold (default
#'   `NULL` = none).
#' @param top_n Integer.  Number of top SNPs to annotate with their name
#'   (default `5L`).
#' @param title Character.  Plot title (default `"Manhattan Plot"`).
#'
#' @return A `ggplot` object.
#'
#' @seealso [run_basic_gwas()], [plot_qq_gwas()]
#'
#' @examples
#' set.seed(6)
#' n <- 100L; m <- 50L
#' pheno <- rnorm(n)
#' gmat  <- matrix(sample(0:2, n * m, replace = TRUE),
#'                 nrow = n,
#'                 dimnames = list(NULL, paste0("SNP", seq_len(m))))
#' pos <- data.frame(marker     = paste0("SNP", seq_len(m)),
#'                   chromosome = rep(1:5, each = 10L),
#'                   position   = rep(seq(1, 100, 10), 5L))
#' g <- run_basic_gwas(pheno, gmat, pos)
#' p <- plot_manhattan(g)
#' # print(p)
#'
#' @export
plot_manhattan <- function(x, threshold = NULL, suggestive = NULL,
                           top_n = 5L, title = "Manhattan Plot") {
  if (!inherits(x, "gwas_result"))
    rlang::abort("`x` must be a `gwas_result` object.")

  res <- x$results[!is.na(x$results$p_value), ]
  if (nrow(res) == 0L) {
    rlang::warn("No non-NA p-values found; returning empty plot.")
    return(ggplot2::ggplot() + ggplot2::labs(title = title))
  }

  res$chromosome <- .chromosome_factor(res$chromosome)
  chr_levels     <- levels(res$chromosome)

  chrom_max    <- tapply(res$position, res$chromosome, max)
  chrom_offset <- c(0, cumsum(chrom_max[-length(chrom_max)]))
  names(chrom_offset) <- chr_levels
  res$cum_pos <- res$position + chrom_offset[as.character(res$chromosome)]

  chr_mid     <- tapply(res$cum_pos, res$chromosome, mean)
  n_chr       <- length(chr_levels)
  chr_colours <- rep(c("#2166ac", "#74add1"), length.out = n_chr)
  names(chr_colours) <- chr_levels

  thr_logp <- if (!is.null(threshold)) threshold else
    -log10(x$bonferroni_threshold)

  p <- ggplot2::ggplot(res,
                       ggplot2::aes(x = .data$cum_pos,
                                    y = .data$neg_log10_p,
                                    colour = .data$chromosome)) +
    ggplot2::geom_point(size = 0.8, alpha = 0.7) +
    ggplot2::geom_hline(yintercept = thr_logp,
                        colour = "red", linetype = "dashed") +
    ggplot2::scale_colour_manual(values = chr_colours, guide = "none") +
    ggplot2::scale_x_continuous(breaks = chr_mid, labels = chr_levels) +
    ggplot2::labs(title = title, x = "Chromosome",
                  y = expression(-log[10](p))) +
    ggplot2::theme_bw() +
    ggplot2::theme(panel.grid.minor = ggplot2::element_blank())

  if (!is.null(suggestive))
    p <- p + ggplot2::geom_hline(yintercept = suggestive,
                                  colour = "blue", linetype = "dotted")

  if (top_n > 0L && nrow(res) > 0L) {
    top_snps <- utils::head(res[order(-res$neg_log10_p), ], top_n)
    p <- p + ggplot2::geom_text(
      data = top_snps,
      ggplot2::aes(x = .data$cum_pos, y = .data$neg_log10_p,
                   label = .data$marker),
      colour = "black", size = 2.5, vjust = -0.4,
      show.legend = FALSE
    )
  }
  p
}

#' Q-Q Plot for GWAS P-values
#'
#' Compares the observed distribution of GWAS p-values against the
#' expected uniform null distribution on a -log10 scale.  Genomic
#' inflation factor \eqn{\lambda} is annotated.
#'
#' @param x A `gwas_result` object **or** a numeric vector of p-values.
#' @param title Character.  Plot title (default `"Q-Q Plot"`).
#' @param conf_band Logical.  Draw 95% confidence band (default `TRUE`).
#'
#' @return A `ggplot` object.
#'
#' @seealso [run_basic_gwas()], [plot_manhattan()]
#'
#' @examples
#' pvals <- runif(500)
#' p <- plot_qq_gwas(pvals)
#' # print(p)
#'
#' @export
plot_qq_gwas <- function(x, title = "Q-Q Plot", conf_band = TRUE) {
  if (inherits(x, "gwas_result")) {
    pvals <- x$results$p_value[!is.na(x$results$p_value)]
  } else if (is.numeric(x)) {
    pvals <- x[!is.na(x)]
  } else {
    rlang::abort(
      "`x` must be a `gwas_result` object or a numeric p-value vector."
    )
  }

  if (length(pvals) == 0L) {
    rlang::warn("No valid p-values found; returning empty plot.")
    return(ggplot2::ggplot() + ggplot2::labs(title = title))
  }

  n   <- length(pvals)
  # Smallest p-value first in both: rank i of n is expected at ppoints(n)[i]
  obs <- -log10(sort(pvals))
  exp <- -log10(stats::ppoints(n))

  chi2_obs <- stats::qchisq(pvals, df = 1L, lower.tail = FALSE)
  lambda   <- stats::median(chi2_obs, na.rm = TRUE) /
              stats::qchisq(0.5, df = 1L)

  qq_df <- data.frame(expected = exp, observed = obs)

  p <- ggplot2::ggplot(qq_df,
                       ggplot2::aes(x = .data$expected,
                                    y = .data$observed)) +
    ggplot2::geom_abline(intercept = 0, slope = 1,
                         colour = "red", linetype = "dashed") +
    ggplot2::geom_point(size = 0.8, colour = "#2166ac", alpha = 0.7) +
    ggplot2::labs(
      title    = title,
      subtitle = sprintf("Genomic inflation lambda = %.3f", lambda),
      x        = expression("Expected" ~ -log[10](p)),
      y        = expression("Observed" ~ -log[10](p))
    ) +
    ggplot2::theme_bw()

  if (conf_band && n >= 2L) {
    upper <- -log10(stats::qbeta(0.025, seq_len(n), n - seq_len(n) + 1))
    lower <- -log10(stats::qbeta(0.975, seq_len(n), n - seq_len(n) + 1))
    band_df <- data.frame(expected = exp, lower = lower, upper = upper)
    p <- p + ggplot2::geom_ribbon(
      data = band_df,
      ggplot2::aes(x = .data$expected,
                   ymin = .data$lower,
                   ymax = .data$upper),
      alpha = 0.2, fill = "grey50", inherit.aes = FALSE
    )
  }
  p
}
