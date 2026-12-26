# Unified Mean Separation Dispatcher

A unified interface that routes to the appropriate post-hoc test based
on the user's choice and the ANOVA model structure. Provides a single
entry point for all mean separation methods in the agristat package.

## Usage

``` r
mean_separation(
  model,
  method = c("tukey", "dmrt", "dunnett", "contrasts"),
  alpha = 0.05,
  control_group = NULL,
  contrast_matrix = NULL,
  ...,
  which = NULL
)
```

## Arguments

- model:

  A fitted `"aov"` object from
  [`stats::aov()`](https://rdrr.io/r/stats/aov.html).

- method:

  Character string selecting the test method: `"dmrt"` (Duncan's MRT),
  `"tukey"` (Tukey's HSD), `"dunnett"` (Dunnett's test), or
  `"contrasts"` (orthogonal contrasts). Default is `"tukey"`.

- alpha:

  Significance level (default `0.05`).

- control_group:

  Character string naming the control group. Required when
  `method = "dunnett"`.

- contrast_matrix:

  Numeric matrix of contrast coefficients. Required when
  `method = "contrasts"`.

- ...:

  Additional arguments passed to the selected test function.

- which:

  Name of the factor to compare, such as `"treatment"` in
  `yield ~ block + treatment`. By default the first factor of the model;
  a message says which one if there are several.

## Value

An S3 object of class `mean_separation_result` containing:

- `method_used`:

  Character naming the method.

- `results`:

  The raw result object from the selected test.

- `means_with_letters`:

  Data frame with treatment, mean, and significance letters (suitable
  for publication tables).

- `recommendations`:

  Character with method selection rationale.

- `alpha`:

  Significance level.

## Details

**Choosing a method:**

|           |                         |                    |
|-----------|-------------------------|--------------------|
| Method    | Use when                | Error rate         |
| DMRT      | Exploratory; max power  | Experimentwise     |
| Tukey     | Confirmatory; all pairs | Family-wise (FWER) |
| Dunnett   | Compare to control only | Family-wise (FWER) |
| Contrasts | Planned comparisons     | Per-contrast       |

## See also

[`dmrt()`](https://lunganlungpg.github.io/agribiostat/reference/dmrt.md),
[`tukey_hsd()`](https://lunganlungpg.github.io/agribiostat/reference/tukey_hsd.md),
[`dunnett_test()`](https://lunganlungpg.github.io/agribiostat/reference/dunnett_test.md),
[`test_contrasts()`](https://lunganlungpg.github.io/agribiostat/reference/test_contrasts.md),
[`plot_means()`](https://lunganlungpg.github.io/agribiostat/reference/plot_means.md)

## Examples

``` r
set.seed(42)
dat <- data.frame(
  y = c(rnorm(5, 10), rnorm(5, 12), rnorm(5, 14)),
  trt = factor(rep(c("A", "B", "C"), each = 5))
)
fit <- aov(y ~ trt, data = dat)

# Tukey HSD (default)
res_tukey <- mean_separation(fit, method = "tukey")
print(res_tukey)
#> Mean Separation: TUKEY
#> ---------------------------------------------
#> Means with significance letters:
#>  treatment     mean letters
#>          C 14.35811       a
#>          B 12.65329       a
#>          A 10.44130       b
#> 
#> Recommendation: Tukey HSD: controls FWER; recommended for confirmatory experiments with all pairwise comparisons. 

# DMRT
res_dmrt <- mean_separation(fit, method = "dmrt")
print(res_dmrt)
#> Mean Separation: DMRT
#> ---------------------------------------------
#> Means with significance letters:
#>  treatment     mean letters
#>          C 14.35811       a
#>          B 12.65329       b
#>          A 10.44130       c
#> 
#> Recommendation: DMRT: maximises power; best for exploratory experiments. More liberal than Tukey. 
```
