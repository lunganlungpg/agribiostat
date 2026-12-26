# Duncan's Multiple Range Test

Performs Duncan's Multiple Range Test (DMRT) for mean separation
following a significant ANOVA. DMRT controls the experimentwise error
rate at \\\alpha\\ for each ordered range of means, allowing more
comparisons to be significant than Tukey's HSD.

## Usage

``` r
dmrt(means, mse, df, alpha = 0.05, n = 1)
```

## Arguments

- means:

  A named numeric vector of treatment means.

- mse:

  Mean squared error (MSE) from the ANOVA error term.

- df:

  Residual degrees of freedom from the ANOVA.

- alpha:

  Significance level (default `0.05`).

- n:

  Either a single integer (balanced replication) or a named integer
  vector of replication counts per treatment (unequal replication).
  Defaults to `1` (each mean is a single observation; set this
  correctly).

## Value

An S3 object of class `dmrt_result` containing:

- `means_table`:

  Data frame with columns `treatment`, `mean`, `letters`, ordered from
  largest to smallest mean.

- `critical_ranges`:

  Named numeric vector of critical range values \\R_p\\ for \\p = 2, 3,
  \ldots, k\\.

- `mse`:

  The MSE used in the test.

- `df`:

  Residual degrees of freedom.

- `alpha`:

  Significance level used.

- `interpretation`:

  Character string summarising the groupings.

## Details

The critical range for a span of \\p\\ means is: \$\$R_p = r\_\alpha(p,
\nu) \times s\_{\bar{y}}\$\$ where \\r\_\alpha(p, \nu)\\ is the Duncan
significant studentised range, approximated here via the Student's \\t\\
distribution as: \$\$r\_\alpha(p, \nu) \approx \sqrt{2} \cdot
t\_{\alpha_p, \nu}\$\$ with \\\alpha_p = 1 - (1 - \alpha)^{p-1}\\, and
\$\$s\_{\bar{y}} = \sqrt{\frac{MSE}{n_h}}\$\$ with \\n_h\\ being the
harmonic mean of replications when replication is unequal.

**Decision guideline:** Use DMRT when the experimental objective is
maximum power to detect treatment differences and the experiment is
exploratory. Prefer Tukey's HSD when controlling the family-wise error
rate is important (e.g., confirmatory studies). Dunnett's test is
preferred when comparisons are only against a control.

## References

Duncan, D.B. (1955). Multiple range and multiple F tests. *Biometrics*,
**11**, 1–42. [doi:10.2307/3001478](https://doi.org/10.2307/3001478)

## See also

[`tukey_hsd()`](https://lunganlungpg.github.io/agribiostat/reference/tukey_hsd.md),
[`dunnett_test()`](https://lunganlungpg.github.io/agribiostat/reference/dunnett_test.md),
[`mean_separation()`](https://lunganlungpg.github.io/agribiostat/reference/mean_separation.md)

## Examples

``` r
means <- c(A = 12.5, B = 10.2, C = 14.8, D = 11.0)
result <- dmrt(means, mse = 2.1, df = 20, alpha = 0.05, n = 5)
print(result)
#> Duncan's Multiple Range Test
#> ----------------------------------------
#> MSE = 2.1000, df = 20, alpha = 0.050
#> Harmonic mean of replications: 5.00
#> 
#> Treatment Means (sorted):
#>  treatment mean letters
#>          C 14.8       a
#>          A 12.5       b
#>          D 11.0      bc
#>          B 10.2       c
#> 
#> Critical Ranges:
#>     R2     R3     R4 
#> 1.9118 2.0068 2.0671 
summary(result)
#> Duncan's Multiple Range Test - Summary
#> =============================================
#> DMRT (alpha = 0.05) groupings: C(a) A(b) D(bc) B(c) 
#> 
#> Means Table:
#>  treatment mean letters
#>          C 14.8       a
#>          A 12.5       b
#>          D 11.0      bc
#>          B 10.2       c
#> 
#> Critical Ranges:
#>     R2     R3     R4 
#> 1.9118 2.0068 2.0671 

# Unequal replication
reps <- c(A = 5, B = 4, C = 6, D = 5)
result2 <- dmrt(means, mse = 2.1, df = 17, alpha = 0.05, n = reps)
print(result2)
#> Duncan's Multiple Range Test
#> ----------------------------------------
#> MSE = 2.1000, df = 17, alpha = 0.050
#> Harmonic mean of replications: 4.90
#> 
#> Treatment Means (sorted):
#>  treatment mean letters
#>          C 14.8       a
#>          A 12.5       b
#>          D 11.0      bc
#>          B 10.2       c
#> 
#> Critical Ranges:
#>     R2     R3     R4 
#> 1.9537 2.0493 2.1094 
```
