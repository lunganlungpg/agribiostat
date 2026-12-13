# Generate a Factorial Experimental Design

Creates a complete factorial design crossing all combinations of two or
more factors. Supports 2-way, 3-way, and higher-order factorials. Each
unique treatment combination (cell) is replicated `replicates` times.

## Usage

``` r
design_factorial(factor_names, factor_levels, replicates, seed = NULL)
```

## Arguments

- factor_names:

  Character vector of factor names (length \\\geq 2\\).

- factor_levels:

  Named list where each element is a character (or numeric) vector of
  levels for the corresponding factor. The list names must match
  `factor_names`.

- replicates:

  Positive integer. Number of replicates per cell.

- seed:

  Integer or `NULL`. Random seed.

## Value

An S3 object of class `c("factorial_design", "field_design")` whose
`layout` data frame contains columns for each factor plus `plot_id`,
`treatment` (concatenated factor-level string), `block` (`NA`), `row`,
and `column`. The `metadata` element includes `contrast_coding` with all
main-effect and interaction term names.

## Details

For a two-factor factorial with factors A (a levels) and B (b levels):
\$\$y\_{ijk} = \mu + \alpha_i + \beta_j + (\alpha\beta)\_{ij} +
\varepsilon\_{ijk}\$\$

## See also

[`design_crd()`](https://lunganlungpg.github.io/agribiostat/reference/design_crd.md),
[`design_rcbd()`](https://lunganlungpg.github.io/agribiostat/reference/design_rcbd.md),
[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md)

## Examples

``` r
d <- design_factorial(
  factor_names  = c("Nitrogen", "Variety"),
  factor_levels = list(
    Nitrogen = c("Low", "High"),
    Variety  = c("V1", "V2", "V3")
  ),
  replicates = 3L,
  seed       = 1L
)
print(d)
#> Field Design: factorial
#>   Treatments  : 6 (High:V2, Low:V1, High:V1, Low:V3, Low:V2, High:V3)
#>   Blocks      : NA
#>   Replications: 3
#>   Plots       : 18
#>   Seed        : 1
nrow(d$layout)   # 2 * 3 * 3 = 18 plots
#> [1] 18
```
