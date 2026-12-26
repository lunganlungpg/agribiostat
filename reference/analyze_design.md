# Analyse an Experimental Design

Dispatches to the appropriate statistical analysis based on the design
type stored in a `field_design` object. Supports CRD, RCBD, factorial,
Latin Square, split-plot, split-split-plot, and strip-plot analyses.

## Usage

``` r
analyze_design(design, response, data)
```

## Arguments

- design:

  A `field_design` object (created by one of the `design_*()`
  functions).

- response:

  Character string. Name of the response variable column in `data`.

- data:

  A data frame containing the response variable and all design columns
  (must include `plot_id` to join with `design$layout`).

## Value

An S3 object of class `c("agristat_aov", "aov")` or
`c("agristat_aov", "lmerMod")` (for split and strip plots), depending on
the design type. The object carries a `design` attribute with the
original `field_design`.

## Details

|  |  |  |
|----|----|----|
| Design | Model | Function |
| CRD | `response ~ treatment` | [`stats::aov()`](https://rdrr.io/r/stats/aov.html) |
| RCBD | `response ~ treatment + block` | [`stats::aov()`](https://rdrr.io/r/stats/aov.html) |
| Factorial | `response ~ A * B * ...` | [`stats::aov()`](https://rdrr.io/r/stats/aov.html) |
| Split-plot | \`response ~ block + A \* B + (1 | whole plot)\` |
| Split-split-plot | \`response ~ block + A \* B \* C + (1 | whole plot) + (1 |
| Strip-plot | \`response ~ block + A \* B + (1 | block:A) + (1 |
| Latin Square | `response ~ row + column + treatment` | [`stats::aov()`](https://rdrr.io/r/stats/aov.html) |

`lmer()` reports F values without p-values. The classical table with one
error term for each plot size, and p-values, comes from
[`anova_table()`](https://lunganlungpg.github.io/agribiostat/reference/anova_table.md).

## See also

[`design_crd()`](https://lunganlungpg.github.io/agribiostat/reference/design_crd.md),
[`design_rcbd()`](https://lunganlungpg.github.io/agribiostat/reference/design_rcbd.md),
[`design_factorial()`](https://lunganlungpg.github.io/agribiostat/reference/design_factorial.md),
[`anova_table()`](https://lunganlungpg.github.io/agribiostat/reference/anova_table.md),
[`plot_anova_diagnostics()`](https://lunganlungpg.github.io/agribiostat/reference/plot_anova_diagnostics.md)

## Examples

``` r
set.seed(1L)
d <- design_crd(c("A", "B", "C"), replicates = 5L, seed = 1L)
df <- d$layout
df$yield <- c(rnorm(5, 10), rnorm(5, 12), rnorm(5, 11))
result <- analyze_design(d, response = "yield", data = df)
summary(result)
#> agristat ANOVA Summary -- Design: CRD
#> 
#>             Df Sum Sq Mean Sq F value Pr(>F)
#> treatment    2   2.42   1.211   0.456  0.644
#> Residuals   12  31.88   2.657               
```
