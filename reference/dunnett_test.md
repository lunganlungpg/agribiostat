# Dunnett's Test for Treatment vs Control Comparisons

Performs Dunnett's test comparing each treatment group against a single
control group. Unlike pairwise tests (Tukey, DMRT), Dunnett's test only
compares treatments to the control, providing greater power for this
restricted set of comparisons while controlling the family-wise error
rate.

## Usage

``` r
dunnett_test(
  response,
  group,
  control,
  alpha = 0.05,
  alternative = c("two.sided", "less", "greater"),
  mse = NULL,
  df = NULL
)
```

## Arguments

- response:

  Numeric vector of response values.

- group:

  Factor or character vector indicating group membership. The control
  group is identified by `control`.

- control:

  Character string naming the control level in `group`.

- alpha:

  Significance level (default `0.05`).

- alternative:

  Direction of the test: `"two.sided"` (default), `"less"`, or
  `"greater"`.

- mse, df:

  Error mean square and its degrees of freedom from a larger model, for
  example with blocks. By default from a one-way ANOVA.

## Value

An S3 object of class `dunnett_result` containing:

- `comparisons`:

  Data frame with columns `treatment`, `estimate`, `se`, `t_stat`,
  `p_value` for each treatment vs control.

- `significant`:

  Named logical vector indicating significance.

- `control`:

  Name of the control group.

- `alpha`:

  Significance level used.

- `alternative`:

  Alternative hypothesis direction.

- `interpretation`:

  Character summary.

## Details

Dunnett's test uses a multivariate \\t\\ critical value that accounts
for the correlation among the treatment-vs-control comparisons. The test
statistic for treatment \\i\\ vs control is: \$\$t_i =
\frac{\bar{y}\_i - \bar{y}\_0}{s_p \sqrt{1/n_i + 1/n_0}}\$\$ where \\s_p
= \sqrt{MSE}\\ is the pooled standard deviation.

Adjusted p-values come from the multivariate \\t\\ distribution of all
treatment-vs-control statistics (via `mvtnorm`), whose correlations are
\\\rho\_{ij} = \sqrt{n_i n_j / ((n_i + n_0)(n_j + n_0))}\\. This is
exact Dunnett, less conservative than Bonferroni.

## See also

[`tukey_hsd()`](https://lunganlungpg.github.io/agribiostat/reference/tukey_hsd.md),
[`dmrt()`](https://lunganlungpg.github.io/agribiostat/reference/dmrt.md),
[`mean_separation()`](https://lunganlungpg.github.io/agribiostat/reference/mean_separation.md)

## Examples

``` r
set.seed(1)
response <- c(rnorm(5, 10), rnorm(5, 13), rnorm(5, 10.5))
group <- factor(rep(c("control", "drugA", "drugB"), each = 5))
res <- dunnett_test(response, group, control = "control")
print(res)
#> Dunnett's Test
#> ----------------------------------------
#> Control: 'control', alpha = 0.050, alternative: two.sided
#> 
#> Comparisons vs Control:
#>  treatment estimate     se t_stat  p_value
#>      drugA   3.0059 0.6945 4.3281 0.001852
#>      drugB   0.4089 0.6945 0.5887 0.784396
#> 
#> Significant vs control:
#> drugA drugB 
#>  TRUE FALSE 
```
