# Generate a Latin Square Design

Creates an \\n \times n\\ Latin Square in which each treatment appears
exactly once in each row and exactly once in each column, providing
two-way blocking against known sources of variation.

## Usage

``` r
design_latin_square(factor_levels, seed = NULL)
```

## Arguments

- factor_levels:

  Character or numeric vector of treatment labels. The number of
  treatments equals the number of rows and columns (\\n =
  \\`length(factor_levels)`).

- seed:

  Integer or `NULL`. Random seed for the random Latin Square generation.

## Value

An S3 object of class `c("latin_square_design", "field_design")` with a
`layout` data frame containing columns: `plot_id`, `treatment`, `block`
(`NA`), `row`, `column`.

## Details

The Latin Square model is: \$\$y\_{ijk} = \mu + \rho_i + \kappa_j +
\tau_k + \varepsilon\_{ijk}\$\$ where \\\rho_i\\, \\\kappa_j\\ are the
row and column blocking effects respectively, and each \\(i, j, k)\\
combination appears once.

## See also

[`design_crd()`](https://lunganlungpg.github.io/agribiostat/reference/design_crd.md),
[`design_rcbd()`](https://lunganlungpg.github.io/agribiostat/reference/design_rcbd.md),
[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md)

## Examples

``` r
d <- design_latin_square(
  factor_levels = c("A", "B", "C", "D"),
  seed          = 2024L
)
print(d)
#> Field Design: latin_square
#>   Treatments  : 4 (A, B, C, D)
#>   Blocks      : NA
#>   Replications: 1
#>   Plots       : 16
#>   Seed        : 2024
d$layout
#>    plot_id treatment block row column
#> 1        1         D  <NA>   1      1
#> 2        2         B  <NA>   1      2
#> 3        3         A  <NA>   1      3
#> 4        4         C  <NA>   1      4
#> 5        5         C  <NA>   2      1
#> 6        6         A  <NA>   2      2
#> 7        7         D  <NA>   2      3
#> 8        8         B  <NA>   2      4
#> 9        9         A  <NA>   3      1
#> 10      10         C  <NA>   3      2
#> 11      11         B  <NA>   3      3
#> 12      12         D  <NA>   3      4
#> 13      13         B  <NA>   4      1
#> 14      14         D  <NA>   4      2
#> 15      15         C  <NA>   4      3
#> 16      16         A  <NA>   4      4
```
