# Suggest Non-Parametric Alternatives

Examines an `assumption_report` and recommends non-parametric (or
variance-robust) alternatives when parametric assumptions are violated.

## Usage

``` r
suggest_nonparametric(assumption_report, n_groups = NULL)
```

## Arguments

- assumption_report:

  An object of class `"assumption_report"` produced by
  [`check_assumptions()`](https://lunganlungpg.github.io/agribiostat/reference/check_assumptions.md).

- n_groups:

  Integer. Number of treatment groups. If `NULL` (default), the value
  stored in `assumption_report$n_groups` is used.

## Value

A named character vector of recommendations. Names are `"normality"`
and/or `"homogeneity"` for the relevant violations. When all assumptions
pass, a single `"parametric"` element is returned.

## See also

[`check_assumptions()`](https://lunganlungpg.github.io/agribiostat/reference/check_assumptions.md),
[`auto_transform()`](https://lunganlungpg.github.io/agribiostat/reference/auto_transform.md)

## Examples

``` r
set.seed(99)
x <- c(rexp(20), rnorm(20, 10))   # non-normal
grp <- rep(c("A", "B"), each = 20)
report <- check_assumptions(x, groups = grp)
suggest_nonparametric(report)
#>                                                                                            normality 
#> "Non-normality detected. Recommended: Mann-Whitney U test (wilcox.test()) for two-group comparison." 
```
