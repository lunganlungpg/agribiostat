# Auto-Transform Data for Normality

Tests a set of candidate transformations (log, sqrt, inverse,
reciprocal, Box-Cox) on a numeric vector and selects the one that yields
the highest Shapiro-Wilk p-value. Returns an S3 object with the best
transformation name, before/after p-values, a formula suggestion, and a
ggplot2 comparison.

## Usage

``` r
auto_transform(x, response_name = "y")
```

## Arguments

- x:

  A numeric vector. NAs are removed before analysis.

- response_name:

  Character string used as the variable name in the `formula_suggestion`
  output (default `"y"`).

## Value

An S3 object of class `"auto_transform_result"` with components:

- `best_transform`:

  Character. Name of the best transformation.

- `original_p_value`:

  Numeric. Shapiro-Wilk p-value on raw data.

- `transformed_p_value`:

  Numeric. Shapiro-Wilk p-value after transformation.

- `lambda`:

  Numeric or `NA`. Box-Cox lambda when applicable.

- `formula_suggestion`:

  Character. E.g., `"y ~ log(x)"`.

- `all_results`:

  Data frame of all transformations tried.

- `plot`:

  A `ggplot` object comparing the original and best transformed
  distributions.

## See also

[`check_assumptions()`](https://lunganlungpg.github.io/agribiostat/reference/check_assumptions.md),
[`suggest_nonparametric()`](https://lunganlungpg.github.io/agribiostat/reference/suggest_nonparametric.md)

## Examples

``` r
set.seed(1)
x <- exp(rnorm(50))   # log-normal data
result <- auto_transform(x)
print(result)
#> Auto-Transform Result
#> ----------------------------------------
#> Best transformation: boxcox
#> Original SW p-value: < 0.001
#> Transformed SW p-value: 0.9241
#> Box-Cox lambda: 0.2822
#> Formula suggestion: y ~ (x^0.282 - 1) / 0.282
```
