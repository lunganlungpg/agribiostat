# Generate a Split-Plot Design

Creates a split-plot experimental design where one factor (the
*whole-plot* factor) is applied to large experimental units, and a
second factor (the *sub-plot* factor) is applied within each whole-plot.

## Usage

``` r
design_split_plot(whole_plot_factor, sub_plot_factor, blocks, seed = NULL)
```

## Arguments

- whole_plot_factor:

  Character vector of whole-plot factor levels.

- sub_plot_factor:

  Character vector of sub-plot factor levels.

- blocks:

  Positive integer. Number of blocks (replications of the whole-plot
  factor).

- seed:

  Integer or `NULL`. Random seed.

## Value

An S3 object of class `c("split_plot_design", "field_design")` with a
`layout` data frame and an `error_structure` list containing
`whole_plot_error` and `sub_plot_error` degrees of freedom.

## Details

The split-plot model contains two error strata: \$\$y\_{ijk} = \mu +
\rho_k + \alpha_i + \delta\_{ik} + \beta_j + (\alpha\beta)\_{ij} +
\varepsilon\_{ijk}\$\$ where \\\delta\_{ik}\\ is the whole-plot error
and \\\varepsilon\_{ijk}\\ is the sub-plot error.

## See also

[`design_split_split_plot()`](https://lunganlungpg.github.io/agribiostat/reference/design_split_split_plot.md),
[`design_strip_plot()`](https://lunganlungpg.github.io/agribiostat/reference/design_strip_plot.md),
[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md)

## Examples

``` r
d <- design_split_plot(
  whole_plot_factor = c("Irrigation-On", "Irrigation-Off"),
  sub_plot_factor   = c("V1", "V2", "V3"),
  blocks            = 4L,
  seed              = 99L
)
print(d)
#> Field Design: split_plot
#>   Treatments  : 6 (Irrigation-Off:V2, Irrigation-Off:V3, Irrigation-Off:V1, Irrigation-On:V3, Irrigation-On:V2, Irrigation-On:V1)
#>   Blocks      : 4
#>   Replications: 4
#>   Plots       : 24
#>   Seed        : 99
```
