# Q-Q Plot for GWAS P-values

Compares the observed distribution of GWAS p-values against the expected
uniform null distribution on a -log10 scale. Genomic inflation factor
\\\lambda\\ is annotated.

## Usage

``` r
plot_qq_gwas(x, title = "Q-Q Plot", conf_band = TRUE)
```

## Arguments

- x:

  A `gwas_result` object **or** a numeric vector of p-values.

- title:

  Character. Plot title (default `"Q-Q Plot"`).

- conf_band:

  Logical. Draw 95% confidence band (default `TRUE`).

## Value

A `ggplot` object.

## See also

[`run_basic_gwas()`](https://lunganlungpg.github.io/agribiostat/reference/run_basic_gwas.md),
[`plot_manhattan()`](https://lunganlungpg.github.io/agribiostat/reference/plot_manhattan.md)

## Examples

``` r
pvals <- runif(500)
p <- plot_qq_gwas(pvals)
# print(p)
```
