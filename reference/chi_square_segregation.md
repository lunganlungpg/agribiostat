# Chi-Square Test for Mendelian Segregation

Tests whether observed offspring counts are consistent with an expected
Mendelian segregation ratio using Pearson's chi-square goodness-of-fit
test.

## Usage

``` r
chi_square_segregation(observed, expected_ratios, alpha = 0.05)
```

## Arguments

- observed:

  Numeric vector of observed counts (integers \\\geq 0\\).

- expected_ratios:

  Numeric vector of the same length as `observed` giving the expected
  ratio (e.g., `c(3, 1)` for a 3:1 ratio).

- alpha:

  Numeric significance level (default `0.05`).

## Value

An S3 object of class `"chi_square_result"` with components:

- `chi_sq_stat`:

  Numeric. The \\\chi^2\\ statistic.

- `p_value`:

  Numeric. P-value from the chi-square distribution.

- `df`:

  Integer. Degrees of freedom.

- `observed`:

  Numeric vector. Supplied observed counts.

- `expected`:

  Numeric vector. Expected counts derived from the total and the ratios.

- `ratio_string`:

  Character. Human-readable ratio string (e.g., `"3:1"`).

- `interpretation`:

  Character. Plain-language conclusion.

- `goodness_of_fit`:

  Logical. `TRUE` if the data are consistent with the expected ratio at
  the given `alpha`.

- `alpha`:

  Numeric. Significance level used.

## Details

The chi-square statistic is: \$\$\chi^2 = \sum\_{i} \frac{(O_i -
E_i)^2}{E_i}\$\$ with degrees of freedom \\df = k - 1\\ where \\k\\ is
the number of classes.

## See also

[`check_assumptions()`](https://lunganlungpg.github.io/agribiostat/reference/check_assumptions.md)

## Examples

``` r
# 3:1 ratio (75 dominant : 25 recessive)
result <- chi_square_segregation(
  observed        = c(75, 25),
  expected_ratios = c(3, 1)
)
print(result)
#> Chi-Square Segregation Test
#> ----------------------------------------
#> Expected ratio: 3:1
#> Observed:  75, 25
#> Expected:  75, 25
#> χ²(1) = 0.000,  p = 1.0000
#> 
#> Data are consistent with a 3:1 ratio at α = 0.05 (p = 1.0000).

# 9:3:3:1 dihybrid ratio
result2 <- chi_square_segregation(
  observed        = c(90, 30, 30, 10),
  expected_ratios = c(9, 3, 3, 1)
)
print(result2)
#> Chi-Square Segregation Test
#> ----------------------------------------
#> Expected ratio: 9:3:3:1
#> Observed:  90, 30, 30, 10
#> Expected:  90, 30, 30, 10
#> χ²(3) = 0.000,  p = 1.0000
#> 
#> Data are consistent with a 9:3:3:1 ratio at α = 0.05 (p = 1.0000).
```
