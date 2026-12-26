# Analyse Genotype-by-Environment (GxE) Interaction

Fits a multi-environment trial (MET) model and decomposes phenotypic
variation into genotype (G), environment (E), and G\*E interaction
components. Stability statistics are computed for each genotype.

## Usage

``` r
analyze_gxe(data, response, genotype = "genotype", environment = "environment")
```

## Arguments

- data:

  A data frame with at least three columns: genotype, environment, and
  the response variable.

- response:

  Character. Name of the numeric response column.

- genotype:

  Character. Name of the genotype column (default `"genotype"`).

- environment:

  Character. Name of the environment column (default `"environment"`).

## Value

An S3 object of class `gxe_result` with components:

- genotype_effects:

  Named numeric vector of genotype main effects.

- env_effects:

  Named numeric vector of environment main effects.

- interaction_matrix:

  Matrix of G\*E interaction deviations (genotypes x environments).

- stability:

  Data frame: genotype, env_variance, mean_yield.

- anova_table:

  ANOVA table (data frame) from the two-way model. It has a line for the
  interaction if there are replicates.

- response:

  Name of the response variable.

## Details

The additive model fitted is: \$\$y\_{ij} = \mu + G_i + E_j +
(GE)\_{ij} + \varepsilon\_{ijk}\$\$

Stability is summarised via:

- Environmental Variance (EV):

  Variance of a genotype's mean across environments.

- GE Interaction:

  Row in the two-way interaction matrix.

- Correlation:

  Pearson correlation of genotype means across environments.

## References

Eberhart, S. A., & Russell, W. A. (1966). Stability parameters for
comparing varieties. *Crop Science*, 6(1), 36–40.

## See also

[`fit_ammi()`](https://lunganlungpg.github.io/agribiostat/reference/fit_ammi.md)

## Examples

``` r
set.seed(1)
df <- expand.grid(genotype = paste0("G", 1:4),
                  environment = paste0("E", 1:3),
                  stringsAsFactors = FALSE)
df$yield <- rnorm(nrow(df), mean = 5, sd = 1)
res <- analyze_gxe(df, response = "yield")
names(res)
#> [1] "genotype_effects"   "env_effects"        "interaction_matrix"
#> [4] "stability"          "anova_table"        "response"          
```
