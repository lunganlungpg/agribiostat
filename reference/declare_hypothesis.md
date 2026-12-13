# Declare a Statistical Hypothesis

Creates a structured S3 object capturing a null hypothesis (\\H_0\\) and
an alternative hypothesis (\\H_1\\) together with the significance level
(\\\alpha\\). The returned object records the declaration date/time and
can be printed or summarised for inclusion in reports.

## Usage

``` r
declare_hypothesis(h0, h1, alpha = 0.05)
```

## Arguments

- h0:

  A non-empty character string stating the null hypothesis (\\H_0\\).

- h1:

  A non-empty character string stating the alternative hypothesis
  (\\H_1\\).

- alpha:

  Numeric significance level strictly between 0 and 1 (default `0.05`).

## Value

An S3 object of class `"hypothesis"` with components:

- `h0_text`:

  Character. The null hypothesis statement.

- `h1_text`:

  Character. The alternative hypothesis statement.

- `alpha`:

  Numeric. Significance level.

- `declared_date`:

  `POSIXct`. Date and time the object was created.

## See also

[`check_assumptions()`](https://lunganlungpg.github.io/agribiostat/reference/check_assumptions.md),
[`auto_transform()`](https://lunganlungpg.github.io/agribiostat/reference/auto_transform.md)

## Examples

``` r
h <- declare_hypothesis(
  h0    = "No significant difference in yield between varieties",
  h1    = "At least one variety differs in yield",
  alpha = 0.05
)
print(h)
#> Hypothesis
#> ----------------------------------------
#> H₀: No significant difference in yield between varieties
#> H₁: At least one variety differs in yield
#> Significance level (α = 0.05)
summary(h)
#> Hypothesis
#> ----------------------------------------
#> H₀: No significant difference in yield between varieties
#> H₁: At least one variety differs in yield
#> Significance level (α = 0.05)
#> Declared: 2026-12-13 14:44:09
```
