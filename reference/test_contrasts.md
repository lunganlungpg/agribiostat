# Orthogonal Contrast Testing

Tests user-defined orthogonal contrasts against the ANOVA error term,
partitioning the treatment sum of squares into single-degree-of-freedom
components.

## Usage

``` r
test_contrasts(
  model,
  contrast_matrix,
  validate = TRUE,
  tol = 1e-08,
  which = NULL
)
```

## Arguments

- model:

  A fitted `"aov"` object.

- contrast_matrix:

  A numeric matrix where each **row** is one contrast. Columns must
  correspond to treatment levels in the same order as
  `levels(treatment_factor)`. Row names are used as contrast labels.
  Columns named after the levels may come in any order.

- validate:

  Logical; whether to validate orthogonality (default `TRUE`).

- tol:

  Tolerance for checking contrast conditions (default `1e-8`).

- which:

  Name of the factor to compare. By default the first factor of the
  model.

## Value

An S3 object of class `contrast_result` containing:

- `contrasts`:

  Data frame: contrast name, SS, df, F, p-value.

- `sum_of_squares_contrasts`:

  Named numeric vector of contrast SS.

- `anova_table`:

  Standard ANOVA table from the fitted model.

- `orthogonal`:

  Logical indicating whether contrasts are orthogonal.

- `interpretation`:

  Character summary.

## Details

For a contrast \\\mathbf{c}^\top \boldsymbol{\mu}\\ with coefficients
\\c_1, \ldots, c_k\\ (satisfying \\\sum c_i = 0\\), the contrast sum of
squares is: \$\$SS_c = \frac{n (\sum c_i \bar{y}\_i)^2}{\sum c_i^2}\$\$
(balanced design with \\n\\ reps per treatment).

Two contrasts \\\mathbf{c}\\ and \\\mathbf{d}\\ are orthogonal when
\\\sum c_i d_i / n_i = 0\\.

## See also

[`dmrt()`](https://lunganlungpg.github.io/agribiostat/reference/dmrt.md),
[`tukey_hsd()`](https://lunganlungpg.github.io/agribiostat/reference/tukey_hsd.md),
[`mean_separation()`](https://lunganlungpg.github.io/agribiostat/reference/mean_separation.md)

## Examples

``` r
set.seed(7)
dat <- data.frame(
  y = c(rnorm(4, 10), rnorm(4, 12), rnorm(4, 14), rnorm(4, 11)),
  trt = factor(rep(c("A", "B", "C", "D"), each = 4))
)
fit <- aov(y ~ trt, data = dat)
cmat <- rbind(
  "A+B vs C+D"  = c( 1,  1, -1, -1),
  "A vs B"      = c( 1, -1,  0,  0),
  "C vs D"      = c( 0,  0,  1, -1)
)
res <- test_contrasts(fit, cmat)
print(res)
#> Orthogonal Contrast Test
#> ---------------------------------------------
#> Orthogonal: TRUE
#> 
#> Contrast Results:
#>    contrast     SS df F_value   p_value
#>  A+B vs C+D 35.071  1  24.386 0.0003431
#>      A vs B  5.661  1   3.936 0.0706212
#>      C vs D 19.366  1  13.466 0.0032095
```
