# Plot ANOVA Diagnostic Plots

Produces a 4-panel diagnostic plot for a fitted model object. The panels
show:

1.  Residuals vs Fitted

2.  Normal Q-Q plot of residuals

3.  Scale-Location (sqrt(\|residuals\|) vs Fitted)

4.  Residuals vs Leverage (Cook's distance contours)

## Usage

``` r
plot_anova_diagnostics(model, which = 1:4)
```

## Arguments

- model:

  An `aov`, `lm`, or `lmerMod` object, or an `agristat_aov` object.

- which:

  Integer vector (1–4) selecting which panels to draw. Default `1:4`
  (all four panels).

## Value

Called for its side effect (base graphics plot). Returns the model
invisibly.

## See also

[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md),
[`plot_field_layout()`](https://lunganlungpg.github.io/agribiostat/reference/plot_field_layout.md)

## Examples

``` r
set.seed(1L)
d   <- design_crd(c("A", "B", "C"), replicates = 5L, seed = 1L)
df  <- d$layout
df$yield <- c(rnorm(5, 10), rnorm(5, 12), rnorm(5, 11))
res <- analyze_design(d, response = "yield", data = df)
plot_anova_diagnostics(res)




```
