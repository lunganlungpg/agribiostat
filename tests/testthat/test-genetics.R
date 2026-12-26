# tests/testthat/test-genetics.R
# Tests for Phase 4: Module 3 - Breeding & Genetics Analytics
# Steps 25-33: design functions, AMMI, heritability, QTL, GWAS

# ============================================================================
# Step 25: Alpha-Lattice and BIBD Design Tests
# ============================================================================

test_that("design_alpha_lattice: basic structure", {
  d <- design_alpha_lattice(20L, 4L, 3L, seed = 1L)
  expect_s3_class(d, "data.frame")
  expect_named(d, c("rep", "block", "plot_id", "genotype"))
  expect_equal(nrow(d), 60L)
})

test_that("design_alpha_lattice: every genotype appears in each replicate", {
  d <- design_alpha_lattice(12L, 3L, 2L, seed = 42L)
  for (r in 1:2) {
    genos_in_rep <- d$genotype[d$rep == r]
    expect_equal(length(unique(genos_in_rep)), 12L)
    expect_equal(length(genos_in_rep), 12L)
  }
})

test_that("design_alpha_lattice: block sizes are correct", {
  d <- design_alpha_lattice(16L, 4L, 3L, seed = 5L)
  block_sizes <- table(d$rep, d$block)
  expect_true(all(block_sizes == 4L))
})

test_that("design_alpha_lattice: plot_id is sequential", {
  d <- design_alpha_lattice(8L, 4L, 2L, seed = 7L)
  expect_equal(d$plot_id, seq_len(nrow(d)))
})

test_that("design_alpha_lattice: reproducible with seed", {
  d1 <- design_alpha_lattice(20L, 4L, 2L, seed = 99L)
  d2 <- design_alpha_lattice(20L, 4L, 2L, seed = 99L)
  expect_identical(d1, d2)
})

test_that("design_alpha_lattice: error on non-divisible block size", {
  expect_error(design_alpha_lattice(10L, 3L, 2L), "evenly")
})

test_that("design_alpha_lattice: error on too-few genotypes", {
  expect_error(design_alpha_lattice(3L, 1L, 2L))
})

test_that("design_incomplete_block: returns field_design", {
  genos <- paste0("G", 1:7)
  d <- design_incomplete_block(genos, block_size = 3L, replicates = 3L,
                               seed = 1L)
  expect_s3_class(d, "field_design")
  expect_equal(d$design_type, "BIBD")
})

test_that("design_incomplete_block: layout has correct columns", {
  d <- design_incomplete_block(paste0("G", 1:7), 3L, 3L, seed = 2L)
  expect_named(d$layout, c("block", "plot_id", "genotype"))
})

test_that("design_incomplete_block: each genotype appears r times", {
  genos <- paste0("G", 1:7)
  d <- design_incomplete_block(genos, block_size = 3L, replicates = 3L,
                               seed = 3L)
  counts <- table(d$layout$genotype)
  expect_true(all(counts == 3L))
})

test_that("design_incomplete_block: parameters list is populated", {
  d <- design_incomplete_block(paste0("G", 1:7), 3L, 3L, seed = 4L)
  expect_equal(d$parameters$v, 7L)
  expect_equal(d$parameters$k, 3L)
  expect_equal(d$parameters$r, 3L)
})

test_that("design_incomplete_block: error when block_size >= length(genotypes)", {
  expect_error(design_incomplete_block(paste0("G", 1:5), 5L, 2L))
})

# ============================================================================
# Step 26: Augmented Design Tests
# ============================================================================

test_that("design_augmented: basic structure", {
  d <- design_augmented(paste0("T", 1:10), c("C1", "C2"), 4L, seed = 1L)
  expect_s3_class(d, "data.frame")
  expect_named(d, c("block", "plot_id", "genotype", "type"))
})

test_that("design_augmented: type column has only check/test", {
  d <- design_augmented(paste0("T", 1:8), c("C1", "C2"), 3L, seed = 2L)
  expect_true(all(d$type %in% c("check", "test")))
})

test_that("design_augmented: checks appear in every block", {
  d <- design_augmented(paste0("T", 1:12), c("C1", "C2", "C3"),
                        replicates_checks = 4L, seed = 3L)
  checks <- d[d$type == "check", ]
  for (b in 1:4) {
    block_checks <- checks$genotype[checks$block == b]
    expect_true(all(c("C1", "C2", "C3") %in% block_checks))
  }
})

test_that("design_augmented: test genotypes appear at most once", {
  tests <- paste0("T", 1:10)
  d <- design_augmented(tests, c("C1", "C2"), 4L, seed = 5L)
  test_counts <- table(d$genotype[d$type == "test"])
  expect_true(all(test_counts == 1L))
})

test_that("design_augmented: all test genotypes are included", {
  tests <- paste0("T", 1:15)
  d <- design_augmented(tests, c("C1"), 3L, seed = 6L)
  included_tests <- unique(d$genotype[d$type == "test"])
  expect_true(all(tests %in% included_tests))
})

test_that("design_augmented: checks take every position of a block", {
  tests <- paste0("T", 1:12)
  first <- vapply(1:400, function(i) {
    d <- design_augmented(tests, c("C1", "C2"), 3L, seed = i)
    c(d$type[d$block == 1][1] == "check", d$type[d$block == 1][6] == "check")
  }, logical(2))
  # 2 checks among 6 plots: a third of the time at each position
  expect_true(all(abs(rowMeans(first) - 1 / 3) < 0.08))
})

test_that("design_augmented: test lines are spread evenly over the blocks", {
  for (n in c(1L, 5L, 9L, 10L, 13L)) {
    d <- design_augmented(paste0("T", seq_len(n)), "C1", 4L, seed = n)
    per_block <- table(factor(d$block[d$type == "test"], 1:4))
    expect_lte(diff(range(per_block)), 1)
    expect_equal(sum(per_block), n)
    expect_equal(d$plot_id, seq_len(nrow(d)))
    expect_false(is.unsorted(d$block))
  }
})

test_that("design_augmented: a genotype is a test line or a check, not both", {
  expect_error(design_augmented(c("A", "B"), c("B", "C"), 2L), "only once")
  expect_error(design_augmented(c("A", "A"), "C", 2L), "only once")
})

test_that("design_augmented: error on empty test_genotypes", {
  expect_error(design_augmented(character(0), c("C1"), 2L))
})

# ============================================================================
# Step 27: GxE Analysis Tests
# ============================================================================

test_that("analyze_gxe: returns gxe_result S3 object", {
  set.seed(10L)
  df <- expand.grid(genotype    = paste0("G", 1:5),
                    environment = paste0("E", 1:4),
                    stringsAsFactors = FALSE)
  df$yield <- rnorm(nrow(df), 5, 1)
  res <- analyze_gxe(df, response = "yield")
  expect_s3_class(res, "gxe_result")
})

test_that("analyze_gxe: output components present", {
  set.seed(11L)
  df <- expand.grid(genotype    = paste0("G", 1:4),
                    environment = paste0("E", 1:3),
                    stringsAsFactors = FALSE)
  df$yield <- rnorm(nrow(df), 5, 1)
  res <- analyze_gxe(df, response = "yield")
  expect_true(all(c("genotype_effects", "env_effects",
                    "interaction_matrix", "stability",
                    "anova_table", "response") %in% names(res)))
})

test_that("analyze_gxe: genotype effects sum to approximately zero", {
  set.seed(12L)
  df <- expand.grid(genotype    = paste0("G", 1:5),
                    environment = paste0("E", 1:3),
                    stringsAsFactors = FALSE)
  df$yield <- rnorm(nrow(df), 5, 1)
  res <- analyze_gxe(df, response = "yield")
  expect_true(abs(sum(res$genotype_effects)) < 1e-9)
})

test_that("analyze_gxe: stability data frame has correct columns", {
  set.seed(13L)
  df <- expand.grid(genotype    = paste0("G", 1:3),
                    environment = paste0("E", 1:4),
                    stringsAsFactors = FALSE)
  df$yield <- rnorm(nrow(df), 5, 1)
  res <- analyze_gxe(df, response = "yield")
  expect_named(res$stability, c("genotype", "env_variance", "mean_yield"))
})

test_that("analyze_gxe: single environment does not error", {
  df <- data.frame(genotype    = c("G1", "G2", "G3"),
                   environment = "E1",
                   yield       = c(5.1, 4.8, 5.3))
  res <- analyze_gxe(df, response = "yield")
  expect_s3_class(res, "gxe_result")
})

test_that("analyze_gxe: print method works", {
  set.seed(14L)
  df <- expand.grid(genotype    = paste0("G", 1:3),
                    environment = paste0("E", 1:3),
                    stringsAsFactors = FALSE)
  df$yield <- rnorm(nrow(df))
  res <- analyze_gxe(df, response = "yield")
  expect_output(print(res), "GxE Interaction")
})

# ============================================================================
# Step 28: AMMI Analysis Tests
# ============================================================================

test_that("fit_ammi: matrix input returns ammi_result", {
  mat <- matrix(c(10,12,11, 9,14,13, 8,11,10), nrow = 3,
                dimnames = list(paste0("G", 1:3), paste0("E", 1:3)))
  am  <- fit_ammi(mat)
  expect_s3_class(am, "ammi_result")
})

test_that("fit_ammi: variance_explained sums to 1", {
  mat <- matrix(rnorm(20), nrow = 4,
                dimnames = list(paste0("G", 1:4), paste0("E", 1:5)))
  am  <- fit_ammi(mat)
  expect_equal(sum(am$variance_explained), 1, tolerance = 1e-6)
})

test_that("fit_ammi: tidy data frame input works", {
  set.seed(20L)
  df <- expand.grid(genotype    = paste0("G", 1:4),
                    environment = paste0("E", 1:3),
                    stringsAsFactors = FALSE)
  df$yield <- rnorm(nrow(df), 5, 1)
  am <- fit_ammi(df, response = "yield")
  expect_s3_class(am, "ammi_result")
  expect_equal(nrow(am$scores),   4L)
  expect_equal(nrow(am$loadings), 3L)
})

test_that("fit_ammi: scores and loadings have correct IPCA column names", {
  mat <- matrix(rnorm(12), nrow = 3,
                dimnames = list(paste0("G", 1:3), paste0("E", 1:4)))
  am  <- fit_ammi(mat)
  expect_true(all(grepl("^IPCA", colnames(am$scores))))
  expect_true(all(grepl("^IPCA", colnames(am$loadings))))
})

test_that("fit_ammi: interaction matrix dimensions correct", {
  mat <- matrix(rnorm(15), nrow = 3,
                dimnames = list(paste0("G", 1:3), paste0("E", 1:5)))
  am  <- fit_ammi(mat)
  expect_equal(dim(am$interaction_matrix), c(3L, 5L))
})

test_that("fit_ammi: SVD accuracy -- reconstruct interaction", {
  set.seed(22L)
  mat <- matrix(rnorm(20), nrow = 4,
                dimnames = list(paste0("G", 1:4), paste0("E", 1:5)))
  am     <- fit_ammi(mat)
  n_axes <- ncol(am$scores)
  sv     <- am$singular_values
  recon  <- am$scores %*% diag(sv, n_axes, n_axes) %*% t(am$loadings)
  int_nona <- am$interaction_matrix
  int_nona[is.na(int_nona)] <- 0
  expect_equal(recon, int_nona, tolerance = 1e-8)
})

test_that("plot_ammi_biplot: returns ggplot object", {
  set.seed(30L)
  df <- expand.grid(genotype    = paste0("G", 1:5),
                    environment = paste0("E", 1:4),
                    stringsAsFactors = FALSE)
  df$yield <- rnorm(nrow(df), 5, 1.5)
  am <- fit_ammi(df, response = "yield")
  p  <- plot_ammi_biplot(am)
  expect_s3_class(p, "ggplot")
})

test_that("plot_ammi_biplot: error on out-of-range axis", {
  mat <- matrix(rnorm(9), nrow = 3,
                dimnames = list(paste0("G", 1:3), paste0("E", 1:3)))
  am  <- fit_ammi(mat)
  expect_error(plot_ammi_biplot(am, pc_x = 10L, pc_y = 2L), "exceed")
})

# ============================================================================
# Step 29: Heritability Calculator Tests
# ============================================================================

test_that("calc_heritability: known H2 value", {
  vc <- data.frame(source   = c("genotype", "residual"),
                   variance = c(2.5, 1.0))
  h  <- calc_heritability(vc, n_boot = 0L)
  expect_equal(h$H2, 2.5 / 3.5, tolerance = 1e-9)
})

test_that("calc_heritability: returns heritability_result class", {
  vc <- data.frame(source   = c("genotype", "residual"),
                   variance = c(1.0, 1.0))
  h  <- calc_heritability(vc, n_boot = 0L)
  expect_s3_class(h, "heritability_result")
})

test_that("calc_heritability: h2 is NA when additive variance absent", {
  vc <- data.frame(source   = c("genotype", "residual"),
                   variance = c(1.5, 0.5))
  h  <- calc_heritability(vc, n_boot = 0L)
  expect_true(is.na(h$h2))
})

test_that("calc_heritability: narrow-sense h2 when additive given", {
  vc <- data.frame(source   = c("genotype", "additive", "residual"),
                   variance = c(2.0, 1.0, 1.0))
  h  <- calc_heritability(vc, n_boot = 0L)
  expect_equal(h$h2, 1.0 / 3.0, tolerance = 1e-9)
})

test_that("calc_heritability: accepts 'error' as synonym for 'residual'", {
  vc <- data.frame(source   = c("genotype", "error"),
                   variance = c(3.0, 1.0))
  h  <- calc_heritability(vc, n_boot = 0L)
  expect_equal(h$H2, 0.75, tolerance = 1e-9)
})

test_that("calc_heritability: CI is ordered and in [0,1]", {
  vc <- data.frame(source   = c("genotype", "residual"),
                   variance = c(2.0, 1.0))
  h  <- calc_heritability(vc, n_genotypes = 12L, n_rep = 3L)
  expect_true(h$ci_H2[1L] <= h$ci_H2[2L])
  expect_true(all(h$ci_H2 >= 0))
  expect_true(all(h$ci_H2 <= 1))
})

test_that("calc_heritability: interpretation is non-empty string", {
  vc <- data.frame(source   = c("genotype", "residual"),
                   variance = c(4.0, 1.0))
  h  <- calc_heritability(vc, n_boot = 0L)
  expect_type(h$interpretation, "character")
  expect_true(nchar(h$interpretation) > 0L)
})

test_that("calc_heritability: error when genotype source missing", {
  vc <- data.frame(source = c("env", "residual"), variance = c(1, 1))
  expect_error(calc_heritability(vc, n_boot = 0L), "genotype")
})

test_that("calc_heritability: print method works", {
  vc <- data.frame(source   = c("genotype", "residual"),
                   variance = c(2.0, 1.0))
  h  <- calc_heritability(vc, n_boot = 0L)
  expect_output(print(h), "Heritability")
})

# ============================================================================
# Step 30: QTL Mapping Tests
# ============================================================================

test_that("prepare_qtl_data: basic output structure", {
  set.seed(50L)
  n <- 30L; m <- 8L
  pheno <- data.frame(id    = paste0("ind", seq_len(n)),
                      yield = rnorm(n))
  markers <- matrix(sample(0:2, n * m, replace = TRUE), nrow = n,
                    dimnames = list(paste0("ind", seq_len(n)),
                                    paste0("M", seq_len(m))))
  res <- prepare_qtl_data(pheno, markers)
  expect_true(all(c("phenotypes", "genotypes", "map_info",
                    "n_individuals", "n_markers", "qc_report") %in%
                    names(res)))
})

test_that("prepare_qtl_data: n_markers equals number of marker columns", {
  set.seed(51L)
  n <- 20L; m <- 5L
  pheno <- data.frame(id = paste0("ind", seq_len(n)), trait = rnorm(n))
  markers <- matrix(sample(0:2, n * m, replace = TRUE), nrow = n,
                    dimnames = list(paste0("ind", seq_len(n)),
                                    paste0("M", seq_len(m))))
  res <- prepare_qtl_data(pheno, markers)
  expect_equal(res$n_markers, m)
})

test_that("prepare_qtl_data: A/H/B coding is converted to 0/1/2", {
  set.seed(52L)
  n <- 10L; m <- 4L
  pheno <- data.frame(id = paste0("i", seq_len(n)), y = rnorm(n))
  markers <- matrix(
    sample(c("A", "H", "B"), n * m, replace = TRUE),
    nrow     = n,
    dimnames = list(paste0("i", seq_len(n)), paste0("M", seq_len(m)))
  )
  res <- prepare_qtl_data(pheno, markers)
  expect_true(is.numeric(res$genotypes))
  expect_true(all(res$genotypes %in% c(0L, 1L, 2L), na.rm = TRUE))
})

test_that("prepare_qtl_data: qc_report has correct columns", {
  set.seed(53L)
  n <- 15L; m <- 6L
  pheno   <- data.frame(id = paste0("ind", seq_len(n)), y = rnorm(n))
  markers <- matrix(sample(0:2, n * m, replace = TRUE), nrow = n,
                    dimnames = list(paste0("ind", seq_len(n)),
                                    paste0("M", seq_len(m))))
  res <- prepare_qtl_data(pheno, markers)
  expect_named(res$qc_report,
               c("marker", "missing_rate", "minor_af", "monomorphic"))
})

test_that("plot_qtl_map: returns ggplot", {
  set.seed(55L)
  scan <- data.frame(chr = rep(1:3, each = 20L),
                     pos = rep(seq(0, 95, 5), 3L),
                     lod = abs(rnorm(60L)))
  p <- plot_qtl_map(scan, threshold = 2.5)
  expect_s3_class(p, "ggplot")
})

test_that("plot_qtl_map: error when required columns missing", {
  df <- data.frame(chr = 1:3, pos = 1:3)
  expect_error(plot_qtl_map(df), "lod")
})

# ============================================================================
# Step 31: GWAS Pipeline Tests
# ============================================================================

test_that("run_basic_gwas: returns gwas_result class", {
  set.seed(60L)
  n <- 80L; m <- 20L
  pheno <- rnorm(n)
  gmat  <- matrix(sample(0:2, n * m, replace = TRUE), nrow = n,
                  dimnames = list(NULL, paste0("SNP", seq_len(m))))
  g <- run_basic_gwas(pheno, gmat)
  expect_s3_class(g, "gwas_result")
})

test_that("run_basic_gwas: results data frame has required columns", {
  set.seed(61L)
  n <- 80L; m <- 20L
  pheno <- rnorm(n)
  gmat  <- matrix(sample(0:2, n * m, replace = TRUE), nrow = n,
                  dimnames = list(NULL, paste0("SNP", seq_len(m))))
  g     <- run_basic_gwas(pheno, gmat)
  expect_true(all(c("marker", "chromosome", "position",
                    "p_value", "neg_log10_p", "beta", "se", "maf") %in%
                    names(g$results)))
})

test_that("run_basic_gwas: n_individuals is correct", {
  set.seed(62L)
  n <- 50L; m <- 10L
  pheno <- rnorm(n)
  gmat  <- matrix(sample(0:2, n * m, replace = TRUE), nrow = n,
                  dimnames = list(NULL, paste0("SNP", seq_len(m))))
  g <- run_basic_gwas(pheno, gmat)
  expect_equal(g$n_individuals, n)
})

test_that("run_basic_gwas: Bonferroni threshold is 0.05/n_tested", {
  set.seed(63L)
  n <- 60L; m <- 30L
  pheno <- rnorm(n)
  gmat  <- matrix(sample(0:2, n * m, replace = TRUE,
                          prob = c(0.25, 0.5, 0.25)),
                  nrow = n,
                  dimnames = list(NULL, paste0("SNP", seq_len(m))))
  g <- run_basic_gwas(pheno, gmat)
  expect_equal(g$bonferroni_threshold, 0.05 / g$n_markers_tested,
               tolerance = 1e-12)
})

test_that("run_basic_gwas: p-values are in (0, 1]", {
  set.seed(64L)
  n <- 60L; m <- 25L
  pheno <- rnorm(n)
  gmat  <- matrix(sample(0:2, n * m, replace = TRUE), nrow = n,
                  dimnames = list(NULL, paste0("SNP", seq_len(m))))
  g     <- run_basic_gwas(pheno, gmat)
  pvals <- g$results$p_value[!is.na(g$results$p_value)]
  expect_true(all(pvals > 0 & pvals <= 1))
})

test_that("run_basic_gwas: error when phenotype length mismatch", {
  n <- 50L; m <- 10L
  pheno <- rnorm(n)
  gmat  <- matrix(sample(0:2, (n + 5L) * m, replace = TRUE),
                  nrow = n + 5L)
  expect_error(run_basic_gwas(pheno, gmat), "length")
})

test_that("run_basic_gwas: binary trait option works", {
  set.seed(65L)
  n <- 80L; m <- 15L
  pheno <- as.numeric(sample(0:1, n, replace = TRUE))
  gmat  <- matrix(sample(0:2, n * m, replace = TRUE), nrow = n,
                  dimnames = list(NULL, paste0("SNP", seq_len(m))))
  g <- run_basic_gwas(pheno, gmat, trait_type = "binary")
  expect_s3_class(g, "gwas_result")
  expect_equal(g$trait_type, "binary")
})

test_that("plot_manhattan: returns ggplot", {
  set.seed(66L)
  n <- 100L; m <- 50L
  pheno <- rnorm(n)
  gmat  <- matrix(sample(0:2, n * m, replace = TRUE),
                  nrow = n,
                  dimnames = list(NULL, paste0("SNP", seq_len(m))))
  pos <- data.frame(marker     = paste0("SNP", seq_len(m)),
                    chromosome = rep(1:5, each = 10L),
                    position   = rep(seq(1, 100, 10), 5L))
  g <- run_basic_gwas(pheno, gmat, pos)
  p <- plot_manhattan(g)
  expect_s3_class(p, "ggplot")
})

test_that("plot_manhattan: point count matches non-NA p-values", {
  set.seed(67L)
  n <- 80L; m <- 40L
  pheno <- rnorm(n)
  gmat  <- matrix(sample(0:2, n * m, replace = TRUE,
                          prob = c(0.25, 0.5, 0.25)),
                  nrow = n,
                  dimnames = list(NULL, paste0("SNP", seq_len(m))))
  g     <- run_basic_gwas(pheno, gmat)
  p     <- plot_manhattan(g)
  n_pts <- sum(!is.na(g$results$p_value))
  # Extract data used for geom_point layer
  built        <- ggplot2::ggplot_build(p)
  layers       <- built$data
  # Find the point layer by looking for the alpha aesthetic
  point_layers <- which(vapply(layers,
                               function(l) "alpha" %in% names(l),
                               logical(1L)))
  point_layer  <- layers[[point_layers[1L]]]
  expect_equal(nrow(point_layer), n_pts)
})

test_that("plot_qq_gwas: numeric p-value vector accepted", {
  set.seed(68L)
  pvals <- runif(200L)
  p     <- plot_qq_gwas(pvals)
  expect_s3_class(p, "ggplot")
})

test_that("plot_qq_gwas: gwas_result object accepted", {
  set.seed(69L)
  n <- 60L; m <- 20L
  pheno <- rnorm(n)
  gmat  <- matrix(sample(0:2, n * m, replace = TRUE), nrow = n,
                  dimnames = list(NULL, paste0("SNP", seq_len(m))))
  g <- run_basic_gwas(pheno, gmat)
  p <- plot_qq_gwas(g)
  expect_s3_class(p, "ggplot")
})

test_that("plot_qq_gwas: error on invalid input type", {
  expect_error(plot_qq_gwas("not a valid input"), "gwas_result")
})

# ============================================================================
# Edge cases
# ============================================================================

test_that("analyze_gxe: single genotype does not error", {
  df <- data.frame(genotype    = "G1",
                   environment = c("E1", "E2", "E3"),
                   yield       = c(4.0, 5.0, 6.0))
  expect_s3_class(analyze_gxe(df, response = "yield"), "gxe_result")
})

test_that("run_basic_gwas: all-missing marker is skipped", {
  set.seed(70L)
  n <- 40L; m <- 5L
  pheno   <- rnorm(n)
  gmat    <- matrix(sample(0:2, n * m, replace = TRUE,
                             prob = c(0.25, 0.5, 0.25)),
                    nrow = n,
                    dimnames = list(NULL, paste0("SNP", seq_len(m))))
  gmat[, 1L] <- NA_real_
  g <- run_basic_gwas(pheno, gmat, min_maf = 0.05)
  expect_true(is.na(g$results$p_value[g$results$marker == "SNP1"]))
})

test_that("calc_heritability: H2 = 0.5 for equal variances", {
  vc <- data.frame(source   = c("genotype", "residual"),
                   variance = c(1.0, 1.0))
  h  <- calc_heritability(vc, n_boot = 0L)
  expect_equal(h$H2, 0.5, tolerance = 1e-9)
})

test_that("format_effect_size: formats correctly", {
  s <- format_effect_size(0.123456, 0.012345, digits = 4L)
  expect_type(s, "character")
  expect_true(grepl("0\\.1235", s))
})

test_that("prepare_qtl_data: error with no matching IDs", {
  pheno   <- data.frame(id = c("a", "b"), y = 1:2)
  markers <- matrix(0L, 2, 2,
                    dimnames = list(c("x", "z"), c("M1", "M2")))
  expect_error(prepare_qtl_data(pheno, markers), "No matching IDs")
})

# Designs and estimates with known properties --------------------------------

test_that("design_incomplete_block() is balanced where a BIBD is known", {
  for (p in list(c(7, 3, 3), c(9, 3, 4), c(6, 3, 5), c(13, 4, 4), c(15, 3, 7), c(16, 4, 5),
                 c(10, 4, 6), c(21, 5, 5), c(25, 5, 6))) {
    d <- design_incomplete_block(paste0("G", seq_len(p[1])), p[2], p[3], seed = 3L)
    incidence <- table(d$layout$block, d$layout$genotype)
    shared <- crossprod(incidence)
    expect_equal(d$design_type, "BIBD")
    expect_equal(max(incidence), 1)
    expect_true(all(diag(shared) == p[3]))
    expect_true(all(shared[upper.tri(shared)] == p[3] * (p[2] - 1) / (p[1] - 1)))
  }
})

test_that("design_incomplete_block() says when the design is not balanced", {
  expect_message(d <- design_incomplete_block(paste0("G", 1:12), 4L, 3L, seed = 1L),
                 "Not balanced")
  expect_equal(d$design_type, "IBD")
  expect_equal(max(table(d$layout$block, d$layout$genotype)), 1)
  expect_equal(d$parameters$concurrence, c(0, 1))
  expect_error(design_incomplete_block(c("A", "B", "B", "C"), 2L, 3L), "duplicates")
})

test_that("design_alpha_lattice() spreads the pairs evenly", {
  for (p in list(c(20, 4, 3), c(12, 3, 2), c(60, 6, 3), c(300, 10, 3))) {
    d <- design_alpha_lattice(p[1], p[2], p[3], seed = 5L)
    expect_true(all(table(d$rep, d$genotype) == 1))
    expect_equal(attr(d, "concurrence"), c(0, 1))
  }
})

test_that("years and numbered genotypes are labels in G by E analyses", {
  set.seed(1)
  met <- expand.grid(rep = 1:3, genotype = c(101, 105, 112, 120), environment = 2021:2023)
  met$yield <- 5 + rnorm(36, 0, 0.5) + c(0, 1, -1)[met$environment - 2020] +
    (met$genotype == 105)
  res <- analyze_gxe(met, "yield")
  expect_equal(res$anova_table$Df, c(3, 2, 6, 24))
  ref <- stats::anova(stats::lm(yield ~ factor(genotype) * factor(environment), data = met))
  expect_equal(res$anova_table[["Sum Sq"]], ref[["Sum Sq"]])
  expect_equal(res$interaction_matrix["105", "2022"],
               mean(met$yield[met$genotype == 105 & met$environment == 2022]) -
                 mean(met$yield[met$genotype == 105]) -
                 mean(met$yield[met$environment == 2022]) + mean(met$yield))
  expect_equal(names(fit_ammi(met)$env_means), c("2021", "2022", "2023"))
  # one value for each cell: the interaction is the residual
  means <- aggregate(yield ~ genotype + environment, data = met, FUN = mean)
  expect_equal(analyze_gxe(means, "yield")$anova_table$Df, c(3, 2, 6))
})

test_that("interaction effects add up to zero with unequal replication", {
  set.seed(2)
  met <- expand.grid(rep = 1:3, genotype = paste0("G", 1:4), environment = c("A", "B"))
  met$yield <- rnorm(24)
  res <- analyze_gxe(met[-(1:2), ], "yield")
  expect_equal(unname(rowSums(res$interaction_matrix)), rep(0, 4))
  expect_equal(unname(colSums(res$interaction_matrix)), rep(0, 2))
})

test_that("heritability interval does not depend on the unit of the yield", {
  tonnes <- data.frame(source = c("genotype", "residual"), variance = c(0.12, 0.2))
  kilos <- transform(tonnes, variance = variance * 1e6)
  a <- calc_heritability(tonnes, n_genotypes = 20, n_rep = 3)
  b <- calc_heritability(kilos, n_genotypes = 20, n_rep = 3)
  expect_equal(a$ci_H2, b$ci_H2)
  # F = 1 + 3 * 0.12 / 0.2 = 2.8 on 19 and 38 degrees of freedom
  f <- 2.8 / qf(c(0.975, 0.025), 19, 38)
  expect_equal(a$ci_H2, (f - 1) / (f + 2))
  expect_equal(a$H2_mean, 0.12 / (0.12 + 0.2 / 3))
  expect_message(none <- calc_heritability(tonnes), "n_genotypes")
  expect_true(is.na(none$ci_H2))
})

test_that("prepare_qtl_data() reports the frequency of the rarer allele", {
  markers <- cbind(m1 = c(0, 0, 0, 1, 2), m2 = c(2, 2, 2, 1, NA), m3 = c(1, 1, 1, 1, 1))
  rownames(markers) <- paste0("L", 1:5)
  qtl <- prepare_qtl_data(data.frame(id = rownames(markers), y = 1:5), markers)
  expect_equal(unname(qtl$qc_report$minor_af), c(0.3, 0.125, 0.5))
})

# ============================================================================
# Genome scans: order of the points, order of the chromosomes, marker codes
# ============================================================================

test_that("plot_qq_gwas: the smallest p-value meets the smallest expected one", {
  set.seed(1)
  p <- stats::runif(500)
  d <- plot_qq_gwas(p)$data
  expect_equal(d$observed, -log10(sort(p)))
  expect_equal(d$expected, -log10(stats::ppoints(500)))
  # Without any effect the points lie on the diagonal
  expect_gt(stats::cor(d$observed, d$expected), 0.98)
  expect_lt(abs(stats::coef(stats::lm(observed ~ expected, d))[[2]] - 1), 0.15)
})

test_that("plot_qq_gwas: the band encloses the diagonal at every point", {
  set.seed(2)
  g    <- plot_qq_gwas(stats::runif(200))
  band <- Filter(function(l) inherits(l$geom, "GeomRibbon"), g$layers)[[1]]$data
  expect_true(all(band$lower < band$expected & band$expected < band$upper))
})

test_that("run_basic_gwas: finds the marker, and sorts chromosomes 1, 2, 10, X", {
  set.seed(1)
  g <- matrix(sample(0:2, 500, TRUE), 100, dimnames = list(NULL, paste0("m", 1:5)))
  y <- 2 * g[, 1] + stats::rnorm(100)
  map <- data.frame(marker = paste0("m", 1:5), chromosome = c("10", "2", "1", "X", "2"),
                    position = c(1, 2, 3, 4, 1))
  r <- run_basic_gwas(y, g, map)
  expect_equal(r$results$chromosome, c("1", "2", "2", "10", "X"))
  expect_equal(levels(plot_manhattan(r)$data$chromosome), c("1", "2", "10", "X"))
  expect_equal(r$results$marker[which.min(r$results$p_value)], "m1")
  expect_equal(r$results$p_value[r$results$marker == "m1"],
               summary(stats::lm(y ~ g[, 1]))$coefficients[2, 4])
  expect_equal(levels(.chromosome_factor(c("chr10", "chrX", "chr9"))), c("chr9", "chr10", "chrX"))
  expect_equal(levels(.chromosome_factor(factor(c("B", "A"), levels = c("B", "A")))), c("B", "A"))
})

test_that("run_basic_gwas: markers coded -1, 0, 1 are refused, not skipped", {
  g <- matrix(sample(-1:1, 300, TRUE), 100)
  expect_error(run_basic_gwas(stats::rnorm(100), g), "0 to 2")
  expect_equal(run_basic_gwas(stats::rnorm(100), g + 1)$n_markers_tested, 3L)
})

test_that("prepare_qtl_data: repeated measurements get the markers of their individual", {
  m <- matrix(c(0, 1, 2, 2, 1, 0), 3, dimnames = list(c("7", "8", "9"), c("m1", "m2")))
  ph <- data.frame(id = c(9, 7, 9, 5, 8), yield = c(9.1, 7.1, 9.2, 5.1, 8.1))
  r  <- prepare_qtl_data(ph, m)
  expect_equal(r$phenotypes$yield, c(9.1, 7.1, 9.2, 8.1))
  expect_equal(unname(r$genotypes[, "m1"]), c(2, 0, 2, 1))
  expect_equal(r$n_individuals, 3L)
  expect_equal(r$qc_report$minor_af, c(0.5, 0.5))   # each individual counts once
})

test_that("prepare_qtl_data: names marker codes that it does not know", {
  m <- matrix(c("A", "a", "H", "B", "-", NA), 3, dimnames = list(1:3, c("m1", "m2")))
  expect_warning(r <- prepare_qtl_data(data.frame(id = 1:3), m), "missing: a$")
  expect_equal(unname(r$genotypes[, "m1"]), c(2, NA, 1))
})
