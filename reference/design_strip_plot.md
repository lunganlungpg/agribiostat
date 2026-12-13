# Generate a Strip-Plot Design

Creates a strip-plot (or split-block) design in which two treatment
factors are applied in orthogonal strips across a field, forming a grid
of intersecting plots. Both main effects and their interaction can be
estimated.

## Usage

``` r
design_strip_plot(row_factor, col_factor, blocks, seed = NULL)
```

## Arguments

- row_factor:

  Character vector of factor levels applied to horizontal strips (rows).

- col_factor:

  Character vector of factor levels applied to vertical strips
  (columns).

- blocks:

  Positive integer. Number of complete blocks.

- seed:

  Integer or `NULL`. Random seed.

## Value

An S3 object of class `c("strip_plot_design", "field_design")`.

## See also

[`design_split_plot()`](https://lunganlungpg.github.io/agribiostat/reference/design_split_plot.md),
[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md)

## Examples

``` r
d <- design_strip_plot(
  row_factor = c("Herbicide-A", "Herbicide-B", "Herbicide-C"),
  col_factor = c("Low-N", "Mid-N", "High-N"),
  blocks     = 3L,
  seed       = 22L
)
print(d)
#> Field Design: strip_plot
#>   Treatments  : 9 (Herbicide-B:Mid-N, Herbicide-B:High-N, Herbicide-B:Low-N, Herbicide-A:Mid-N, Herbicide-A:High-N, Herbicide-A:Low-N, Herbicide-C:Mid-N, Herbicide-C:High-N, Herbicide-C:Low-N)
#>   Blocks      : 3
#>   Replications: 3
#>   Plots       : 27
#>   Seed        : 22
```
