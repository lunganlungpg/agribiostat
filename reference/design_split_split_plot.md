# Generate a Split-Split-Plot Design

Extends the split-plot design to three factor levels: whole-plot,
sub-plot, and sub-sub-plot. This design has three error strata.

## Usage

``` r
design_split_split_plot(
  whole_plot_factor,
  sub_plot_factor,
  sub_sub_plot_factor,
  blocks,
  seed = NULL
)
```

## Arguments

- whole_plot_factor:

  Character vector of whole-plot factor levels.

- sub_plot_factor:

  Character vector of sub-plot factor levels.

- sub_sub_plot_factor:

  Character vector of sub-sub-plot factor levels.

- blocks:

  Positive integer \>= 2. Number of blocks.

- seed:

  Integer or `NULL`. Random seed.

## Value

An S3 object of class `c("split_split_plot_design", "field_design")`
with three-stratum `error_structure`.

## See also

[`design_split_plot()`](https://lunganlungpg.github.io/agribiostat/reference/design_split_plot.md),
[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md)

## Examples

``` r
d <- design_split_split_plot(
  whole_plot_factor     = c("Tillage-Deep", "Tillage-Shallow"),
  sub_plot_factor       = c("Irrigation-On", "Irrigation-Off"),
  sub_sub_plot_factor   = c("V1", "V2"),
  blocks                = 3L,
  seed                  = 5L
)
print(d)
#> Field Design: split_split_plot
#>   Treatments  : 8 (Tillage-Shallow:Irrigation-On:V1, Tillage-Shallow:Irrigation-On:V2, Tillage-Shallow:Irrigation-Off:V1, Tillage-Shallow:Irrigation-Off:V2, Tillage-Deep:Irrigation-Off:V1, Tillage-Deep:Irrigation-Off:V2, Tillage-Deep:Irrigation-On:V1, Tillage-Deep:Irrigation-On:V2)
#>   Blocks      : 3
#>   Replications: 3
#>   Plots       : 24
#>   Seed        : 5
```
