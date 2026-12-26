# ANOVA Table with the Right Error Term for Each Factor

Factors that were applied to large plots must be tested against the
variation between large plots. For split-plot, split-split-plot and
strip-plot designs the table therefore has one error line for each plot
size. For all other designs it is the usual table of
[`stats::aov()`](https://rdrr.io/r/stats/aov.html).

## Usage

``` r
anova_table(x)
```

## Arguments

- x:

  An `agristat_aov` object from
  [`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md).

## Value

A data frame with the columns `Source`, `Df`, `SS`, `MS`, `F value` and
`p value`. Each F value uses the next error line below it.

## Details

The table needs a complete trial. With missing plots the sums of squares
are not unique; use the mixed model in `x$model` then.

## See also

[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md),
[`compute_error_terms()`](https://lunganlungpg.github.io/agribiostat/reference/compute_error_terms.md)

## Examples

``` r
set.seed(3)
d <- design_split_plot(c("Dry", "Wet"), c("V1", "V2", "V3"), blocks = 4, seed = 3)
df <- d$layout
df$yield <- 5 + (df$whole_plot_level == "Wet") + rnorm(nrow(df), 0, 0.3)
anova_table(analyze_design(d, "yield", df))
#> Registered S3 method overwritten by 'lme4':
#>   method           from
#>   na.action.merMod car 
#> boundary (singular) fit: see help('isSingular')
#>                            Source Df         SS         MS     F value
#> 1                           block  3 0.47512746 0.15837582          NA
#> 2                whole_plot_level  1 5.71727320 5.71727320 117.8902446
#> 3             Error (whole plots)  3 0.14548973 0.04849658          NA
#> 4                  sub_plot_level  2 0.01327218 0.00663609   0.0883776
#> 5 whole_plot_level:sub_plot_level  2 0.09535062 0.04767531   0.6349265
#> 6               Error (sub-plots) 12 0.90105505 0.07508792          NA
#>       p value
#> 1          NA
#> 2 0.001671662
#> 3          NA
#> 4 0.916005384
#> 5 0.546878435
#> 6          NA
```
