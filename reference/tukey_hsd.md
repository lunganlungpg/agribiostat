# Tukey's Honestly Significant Difference Test

Performs Tukey's HSD test for all pairwise comparisons of treatment
means following a significant ANOVA. This is a wrapper around
[`stats::TukeyHSD()`](https://rdrr.io/r/stats/TukeyHSD.html) with
enhanced output including significance letter assignment.

## Usage

``` r
tukey_hsd(model, mse = NULL, df = NULL, n = NULL, alpha = 0.05, which = NULL)
```

## Arguments

- model:

  A fitted model of class `"aov"` (from
  [`stats::aov()`](https://rdrr.io/r/stats/aov.html)), or a named
  numeric vector of treatment means (requires `mse` and `df`).

- mse:

  Mean squared error. Required when `model` is a numeric vector.

- df:

  Residual degrees of freedom. Required when `model` is a numeric
  vector.

- n:

  Replication count(s). Required when `model` is a numeric vector.
  Either a single integer or a named integer vector.

- alpha:

  Significance level (default `0.05`).

- which:

  Name of the model term to compare, such as `"variety"` or
  `"nitrogen:variety"`. By default the first factor of the model; a
  message says which one if there are several.

## Value

An S3 object of class `tukey_result` containing:

- `comparisons`:

  Data frame with columns `comparison`, `diff`, `lwr`, `upr`, `p_adj`.

- `letters`:

  Named character vector of significance letters.

- `alpha`:

  Significance level used.

- `interpretation`:

  Character summary of the test.

## Details

The Tukey HSD critical value is: \$\$HSD = q\_{\alpha, k, \nu}
\sqrt{\frac{MSE}{n}}\$\$ where \\q\_{\alpha, k, \nu}\\ is the
studentised range statistic, \\k\\ is the number of treatments, and
\\\nu\\ is the residual df.

Tukey's HSD controls the family-wise error rate (FWER) at \\\alpha\\ for
all \\\binom{k}{2}\\ pairwise comparisons simultaneously, making it more
conservative than DMRT but less conservative than Bonferroni.

## See also

[`dmrt()`](https://lunganlungpg.github.io/agribiostat/reference/dmrt.md),
[`dunnett_test()`](https://lunganlungpg.github.io/agribiostat/reference/dunnett_test.md),
[`mean_separation()`](https://lunganlungpg.github.io/agribiostat/reference/mean_separation.md)

## Examples

``` r
set.seed(42)
dat <- data.frame(
  y = c(rnorm(5, 10), rnorm(5, 12), rnorm(5, 14)),
  trt = factor(rep(c("A", "B", "C"), each = 5))
)
fit <- aov(y ~ trt, data = dat)
res <- tukey_hsd(fit)
print(res)
#> Tukey HSD
#> ----------------------------------------
#> Tukey HSD (alpha = 0.05): 2 of 3 pairwise comparisons are significant. 
#> 
#>  comparison   diff     lwr    upr  p_adj
#>         B-A 2.2120  0.3582 4.0657 0.0200
#>         C-A 3.9168  2.0631 5.7705 0.0003
#>         C-B 1.7048 -0.1489 3.5586 0.0726
```
