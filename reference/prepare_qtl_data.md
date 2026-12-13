# Prepare Data for QTL Mapping

Validates and reformats phenotype and marker genotype data for
downstream QTL analysis, e.g. with the **qtl** package.

## Usage

``` r
prepare_qtl_data(phenotypes, marker_genotypes, map_info = NULL, id_col = "id")
```

## Arguments

- phenotypes:

  A data frame with at minimum one numeric column for the trait of
  interest and an `id` column matching row names/IDs in
  `marker_genotypes`.

- marker_genotypes:

  A matrix or data frame (individuals in rows, markers in columns).
  Values should be 0/1/2 or A/H/B.

- map_info:

  Optional data frame with columns `marker` and `chromosome` (and
  optionally `position`).

- id_col:

  Character. Name of the individual ID column in `phenotypes` (default
  `"id"`).

## Value

A named list with components:

- phenotypes:

  Aligned phenotype data frame.

- genotypes:

  Numeric marker matrix (0/1/2 coding).

- map_info:

  Map data frame (may be auto-generated).

- n_individuals:

  Integer.

- n_markers:

  Integer.

- qc_report:

  Data frame with per-marker QC statistics.

## Details

Marker coding:

- Numeric (0, 1, 2): AA, Aa, aa.

- Character (A, H, B): converted to (2, 1, 0).

## See also

[`plot_qtl_map()`](https://lunganlungpg.github.io/agribiostat/reference/plot_qtl_map.md),
[`run_basic_gwas()`](https://lunganlungpg.github.io/agribiostat/reference/run_basic_gwas.md)

## Examples

``` r
set.seed(4)
n <- 50L; m <- 10L
pheno <- data.frame(id = paste0("ind", seq_len(n)),
                    yield = rnorm(n))
markers <- matrix(sample(0:2, n * m, replace = TRUE), nrow = n,
                  dimnames = list(paste0("ind", seq_len(n)),
                                  paste0("M", seq_len(m))))
qtl_data <- prepare_qtl_data(pheno, markers)
qtl_data$n_markers
#> [1] 10
```
