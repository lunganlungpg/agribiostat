# Check Statistical Assumptions

Runs a battery of assumption tests on a numeric vector or on a fitted
model. By default a Shapiro-Wilk normality test is performed. When a
grouping variable is supplied, Levene's test for homogeneity of variance
is added.

## Usage

``` r
check_assumptions(x, groups = NULL, alpha = 0.05)
```

## Arguments

- x:

  A numeric vector (NAs are silently removed before testing), or a
  fitted model: the result of
  [`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md),
  [`stats::aov()`](https://rdrr.io/r/stats/aov.html) or
  [`stats::lm()`](https://rdrr.io/r/stats/lm.html). `groups` is not
  needed then, except for Levene's test.

- groups:

  An optional factor or character vector of the same length as `x`
  identifying group membership. Required for Levene's test.

- alpha:

  Numeric significance level (default `0.05`).

## Value

An S3 object of class `"assumption_report"` with components:

- `test_results`:

  Data frame with columns `test_name`, `statistic`, `p_value`,
  `passed_at_alpha`.

- `interpretation`:

  Named character vector — `"PASS"` or `"FAIL"` for each test.

- `recommendation`:

  Character string with a plain-language suggestion (e.g., apply a
  transformation or use a non-parametric test).

- `alpha`:

  The significance level used.

- `n_groups`:

  Integer. Number of distinct groups (or `NA` if no grouping variable
  was supplied).

- `tested`:

  What the Shapiro-Wilk test was applied to.

## Details

The analysis of variance needs normal *errors*, not normal yields: with
different treatment means the yields themselves have several peaks. With
`groups` the Shapiro-Wilk test therefore uses the deviations from the
group means. With blocks, or for any other design, give the fitted model
instead of the numbers; its residuals are tested then. The result is an
S3 object of class `"assumption_report"` containing test statistics,
pass/fail flags, and a plain-language recommendation.

## See also

[`auto_transform()`](https://lunganlungpg.github.io/agribiostat/reference/auto_transform.md),
[`suggest_nonparametric()`](https://lunganlungpg.github.io/agribiostat/reference/suggest_nonparametric.md)

## Examples

``` r
set.seed(42)
x <- rnorm(30, mean = 5, sd = 1)
report <- check_assumptions(x)
print(report)
#> Assumption Report
#> ----------------------------------------
#> Significance level: α = 0.05
#> 
#> Normality of the values
#> 
#> Test Results:
#>   Shapiro-Wilk         stat = 0.962  p = 0.3500  [PASS]
#> 
#> Recommendation:
#>   Assumptions appear to be met. Proceed with standard parametric
#>   analysis.

# With grouping variable (adds Levene's test)
grp <- rep(c("A", "B", "C"), each = 10)
report2 <- check_assumptions(x, groups = grp)
summary(report2)
#> Assumption Report
#> ----------------------------------------
#> Significance level: α = 0.05
#> 
#> Normality of the deviations from the group means
#> 
#> Test Results:
#>   Shapiro-Wilk         stat = 0.975  p = 0.6834  [PASS]
#>   Levene               stat = 1.605  p = 0.2195  [PASS]
#> 
#> Recommendation:
#>   Assumptions appear to be met. Proceed with standard parametric
#>   analysis.
```
