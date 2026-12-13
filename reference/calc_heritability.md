# Compute Broad- and Narrow-Sense Heritability

Estimates broad-sense heritability \\H^2\\ and, optionally, narrow-sense
heritability \\h^2\\ from a data frame of variance components obtained
from a REML fit (e.g., via
[`lme4::lmer()`](https://rdrr.io/pkg/lme4/man/lmer.html)).

## Usage

``` r
calc_heritability(
  variance_components,
  n_boot = 1000L,
  ci_level = 0.95,
  seed = NULL
)
```

## Arguments

- variance_components:

  A data frame with columns `source` (character) and `variance`
  (numeric). Required sources: `"genotype"` and `"residual"` (or
  `"error"`). Optional: `"additive"`.

- n_boot:

  Integer. Number of bootstrap replicates for confidence intervals
  (default `1000L`; set to `0L` to skip).

- ci_level:

  Numeric. Confidence level (default `0.95`).

- seed:

  Integer or `NULL`. Random seed for bootstrap.

## Value

An S3 object of class `heritability_result` with components:

- H2:

  Broad-sense heritability estimate.

- h2:

  Narrow-sense heritability estimate (`NA` if additive variance not
  provided).

- ci_H2:

  Two-element numeric vector: lower and upper CI for \\H^2\\ (or `NA` if
  `n_boot = 0`).

- ci_h2:

  Two-element numeric vector for \\h^2\\ (`NA` if not computed).

- variance_components:

  The input data frame.

- interpretation:

  A character string with a plain-language summary.

## Details

\$\$H^2 = \frac{V_G}{V_G + V_E}\$\$ \$\$h^2 = \frac{V_A}{V_G + V_E}\$\$

Optional bootstrap confidence intervals are computed by resampling the
ratio statistic.

## References

Falconer, D. S., & Mackay, T. F. C. (1996). *Introduction to
Quantitative Genetics* (4th ed.). Longman.

Holland, J. B., Nyquist, W. E., & Cervantes-Martinez, C. T. (2003).
Estimating and interpreting heritability for plant breeding. *Plant
Breeding Reviews*, 22, 9–112.

## See also

[`analyze_gxe()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_gxe.md),
[`fit_ammi()`](https://lunganlungpg.github.io/agribiostat/reference/fit_ammi.md)

## Examples

``` r
vc <- data.frame(
  source   = c("genotype", "residual"),
  variance = c(2.5, 1.0)
)
h <- calc_heritability(vc, n_boot = 0L)
h$H2  # 0.714...
#> [1] 0.7142857
```
