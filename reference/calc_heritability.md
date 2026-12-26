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
  seed = NULL,
  n_genotypes = NULL,
  n_rep = NULL
)
```

## Arguments

- variance_components:

  A data frame with columns `source` (character) and `variance`
  (numeric). Required sources: `"genotype"` and `"residual"` (or
  `"error"`). Optional: `"additive"`.

- n_boot:

  Integer. Kept for older code: `0L` leaves out the confidence
  intervals. They are exact now and need no bootstrap.

- ci_level:

  Numeric. Confidence level (default `0.95`).

- seed:

  Not used any more.

- n_genotypes:

  Integer. Number of genotypes in the trial.

- n_rep:

  Integer. Number of replicates (complete blocks), at least 2.

## Value

An S3 object of class `heritability_result` with components:

- H2:

  Broad-sense heritability estimate.

- h2:

  Narrow-sense heritability estimate (`NA` if additive variance not
  provided).

- H2_mean:

  Heritability of genotype means over `n_rep` replicates, \\V_G / (V_G +
  V_E / r)\\ (`NA` without `n_rep`).

- ci_H2:

  Two-element numeric vector: lower and upper CI for \\H^2\\ (`NA`
  without `n_genotypes` and `n_rep`).

- ci_h2:

  Two-element numeric vector for \\h^2\\, with \\V_A / V_G\\ taken as
  known (`NA` if not computed).

- variance_components:

  The input data frame.

- interpretation:

  A character string with a plain-language summary.

## Details

\$\$H^2 = \frac{V_G}{V_G + V_E}\$\$ \$\$h^2 = \frac{V_A}{V_G + V_E}\$\$

Variance components alone do not say how precise they are. The
confidence interval therefore needs the size of the trial, `n_genotypes`
and `n_rep`. It is the exact interval from the F distribution for a
balanced trial in complete blocks (Knapp et al. 1985).

## References

Falconer, D. S., & Mackay, T. F. C. (1996). *Introduction to
Quantitative Genetics* (4th ed.). Longman.

Holland, J. B., Nyquist, W. E., & Cervantes-Martinez, C. T. (2003).
Estimating and interpreting heritability for plant breeding. *Plant
Breeding Reviews*, 22, 9–112.

Knapp, S. J., Stroup, W. W., & Ross, W. M. (1985). Exact confidence
intervals for heritability on a progeny mean basis. *Crop Science*,
25(1), 192–194.

## See also

[`analyze_gxe()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_gxe.md),
[`fit_ammi()`](https://lunganlungpg.github.io/agribiostat/reference/fit_ammi.md)

## Examples

``` r
vc <- data.frame(
  source   = c("genotype", "residual"),
  variance = c(2.5, 1.0)
)
h <- calc_heritability(vc, n_genotypes = 30, n_rep = 3)
h$H2  # 0.714...
#> [1] 0.7142857
h$ci_H2
#> [1] 0.5479487 0.8395188
```
