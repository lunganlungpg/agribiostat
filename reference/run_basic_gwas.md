# Run a Basic GWAS (Genome-Wide Association Study)

Performs marker-by-marker association tests between a phenotype vector
and a matrix of SNP genotypes (coded 0/1/2). Supports linear regression
for quantitative traits and logistic regression for binary traits.

## Usage

``` r
run_basic_gwas(
  phenotype,
  marker_genotypes,
  marker_positions = NULL,
  trait_type = "quantitative",
  min_maf = 0.05
)
```

## Arguments

- phenotype:

  Numeric vector (quantitative) or integer vector of 0/1 (binary) trait
  values. Length must equal `nrow(marker_genotypes)`.

- marker_genotypes:

  Numeric matrix (individuals x SNPs, 0/1/2 coding). Column names are
  used as marker IDs.

- marker_positions:

  A data frame with columns `marker`, `chromosome`, and `position`. If
  `NULL`, a default layout is generated.

- trait_type:

  Character. `"quantitative"` (default) or `"binary"`.

- min_maf:

  Numeric. Minimum minor allele frequency filter (default `0.05`).

## Value

An S3 object of class `gwas_result` with components:

- results:

  Data frame: `marker`, `chromosome`, `position`, `p_value`,
  `neg_log10_p`, `beta`, `se`, `maf`.

- trait_type:

  `"quantitative"` or `"binary"`.

- n_individuals:

  Number of individuals analysed.

- n_markers_tested:

  Number of SNPs after MAF filter.

- bonferroni_threshold:

  Bonferroni-corrected p-value threshold.

## Details

For each SNP \\j\\, the model is: \$\$y = \mu + \beta_j x_j +
\varepsilon\$\$ where \\x_j \in \\0,1,2\\\\ is the allele dosage.
P-values are from the Wald test; effect sizes are the regression
coefficient \\\hat{\beta}\_j\\.

## References

Visscher, P. M., Wray, N. R., Zhang, Q., et al. (2017). 10 years of GWAS
discovery: biology, function, and translation. *American Journal of
Human Genetics*, 101(1), 5–22.

## See also

[`plot_manhattan()`](https://lunganlungpg.github.io/agribiostat/reference/plot_manhattan.md),
[`plot_qq_gwas()`](https://lunganlungpg.github.io/agribiostat/reference/plot_qq_gwas.md),
[`prepare_qtl_data()`](https://lunganlungpg.github.io/agribiostat/reference/prepare_qtl_data.md)

## Examples

``` r
set.seed(6)
n <- 100L; m <- 50L
pheno <- rnorm(n)
gmat  <- matrix(sample(0:2, n * m, replace = TRUE,
                        prob = c(0.25, 0.5, 0.25)),
                nrow = n,
                dimnames = list(NULL, paste0("SNP", seq_len(m))))
pos <- data.frame(marker     = paste0("SNP", seq_len(m)),
                  chromosome = rep(1:5, each = 10L),
                  position   = rep(seq(1, 100, 10), 5L))
g <- run_basic_gwas(pheno, gmat, pos)
nrow(g$results)
#> [1] 50
```
