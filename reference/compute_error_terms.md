# Compute Error Term Degrees of Freedom for a Design

A convenience accessor for the design's error structure that returns a
named numeric vector of degrees of freedom for each error stratum in the
`field_design` object.

## Usage

``` r
compute_error_terms(design)
```

## Arguments

- design:

  A `field_design` object.

## Value

Named numeric vector of degrees of freedom.

## See also

[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md),
[`design_split_plot()`](https://lunganlungpg.github.io/agribiostat/reference/design_split_plot.md)

## Examples

``` r
d <- design_split_plot(
  whole_plot_factor = c("I+", "I-"),
  sub_plot_factor   = c("V1", "V2", "V3"),
  blocks = 4L, seed = 1L
)
compute_error_terms(d)
#> whole_plot_error   sub_plot_error 
#>                4               16 
```
