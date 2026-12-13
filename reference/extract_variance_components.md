# Extract Variance Components from a Mixed Model

Pulls the REML variance components out of a mixed model fitted by
[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md)
(split-plot and split-split-plot designs) or directly by
[`lme4::lmer()`](https://rdrr.io/pkg/lme4/man/lmer.html). The result
plugs straight into
[`calc_heritability()`](https://lunganlungpg.github.io/agribiostat/reference/calc_heritability.md).

## Usage

``` r
extract_variance_components(model)
```

## Arguments

- model:

  A fitted `lmerMod` object.

## Value

A data frame with columns `source` and `variance`. For models that are
not `lmerMod` (e.g. an `aov` fit for a CRD) a warning is issued and `NA`
is returned, since a model without random effects has no variance
components to give.

## See also

[`calc_heritability()`](https://lunganlungpg.github.io/agribiostat/reference/calc_heritability.md)

## Examples

``` r
d  <- design_split_plot(c("I+", "I-"), c("V1", "V2"), blocks = 4L, seed = 1L)
df <- d$layout
df$yield <- stats::rnorm(nrow(df), 10)
m  <- analyze_design(d, response = "yield", data = df)
extract_variance_components(m$model)
#>          source  variance
#> 1 whole_plot_id 0.6021118
#> 2      residual 0.4980945
```
