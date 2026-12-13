# Manhattan Plot for GWAS Results

Plots SNP association p-values across the genome, with chromosomes shown
in alternating colours and a Bonferroni significance threshold line.

## Usage

``` r
plot_manhattan(
  x,
  threshold = NULL,
  suggestive = NULL,
  top_n = 5L,
  title = "Manhattan Plot"
)
```

## Arguments

- x:

  A `gwas_result` object returned by
  [`run_basic_gwas()`](https://lunganlungpg.github.io/agribiostat/reference/run_basic_gwas.md).

- threshold:

  Numeric. -log10(p) significance threshold line (default `NULL` uses
  the Bonferroni threshold stored in `x`).

- suggestive:

  Numeric or `NULL`. Suggestive threshold (default `NULL` = none).

- top_n:

  Integer. Number of top SNPs to annotate with their name (default
  `5L`).

- title:

  Character. Plot title (default `"Manhattan Plot"`).

## Value

A `ggplot` object.

## See also

[`run_basic_gwas()`](https://lunganlungpg.github.io/agribiostat/reference/run_basic_gwas.md),
[`plot_qq_gwas()`](https://lunganlungpg.github.io/agribiostat/reference/plot_qq_gwas.md)

## Examples

``` r
set.seed(6)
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
# print(p)
```
