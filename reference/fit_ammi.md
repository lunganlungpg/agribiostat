# Fit an AMMI (Additive Main Effects and Multiplicative Interaction) Model

Decomposes a two-way genotype-by-environment table using the AMMI
method: main effects are removed by ANOVA, and the residual interaction
matrix is decomposed by Singular Value Decomposition (SVD) to extract
principal components (IPCA axes).

## Usage

``` r
fit_ammi(
  data,
  response = "yield",
  genotype = "genotype",
  environment = "environment"
)
```

## Arguments

- data:

  A matrix (genotypes in rows, environments in columns) of mean trait
  values, OR a tidy data frame with columns for genotype, environment,
  and the response. Row names of the matrix are genotype labels; column
  names are environment labels.

- response:

  Character. Name of the response column if `data` is a tidy data frame
  (ignored if `data` is a matrix).

- genotype:

  Character. Genotype column name for tidy input (default `"genotype"`).

- environment:

  Character. Environment column name for tidy input (default
  `"environment"`).

## Value

An S3 object of class `ammi_result` with components:

- scores:

  Matrix of genotype scores (genotypes x IPCA axes).

- loadings:

  Matrix of environment loadings (environments x IPCA axes).

- singular_values:

  Numeric vector of singular values.

- variance_explained:

  Numeric vector of proportion of interaction variance explained by each
  IPCA axis.

- genotype_means:

  Named vector of genotype means.

- env_means:

  Named vector of environment means.

- grand_mean:

  Grand mean.

- interaction_matrix:

  The residual interaction matrix fed to SVD.

## Details

The AMMI model is: \$\$y\_{ij} = \mu + G_i + E_j + \sum\_{n=1}^{N}
\lambda_n \gamma\_{in} \delta\_{jn} + \varepsilon\_{ij}\$\$ where
\\\lambda_n\\ are singular values, \\\gamma\_{in}\\ genotype scores, and
\\\delta\_{jn}\\ environment loadings.

## References

Gauch, H. G. (1988). Model selection and validation for yield trials
with interaction. *Biometrics*, 44(3), 705–715.

Zobel, R. W., Wright, M. J., & Gauch, H. G. (1988). Statistical analysis
of a yield trial. *Agronomy Journal*, 80(3), 388–393.

## See also

[`plot_ammi_biplot()`](https://lunganlungpg.github.io/agribiostat/reference/plot_ammi_biplot.md),
[`analyze_gxe()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_gxe.md)

## Examples

``` r
# Matrix input
mat <- matrix(c(10,12,11, 9,14,13, 8,11,10), nrow = 3,
              dimnames = list(paste0("G", 1:3), paste0("E", 1:3)))
am <- fit_ammi(mat)
am$variance_explained
#> [1] 1.000000e+00 3.284062e-31

# Tidy data frame input
set.seed(2)
df <- expand.grid(genotype = paste0("G", 1:4),
                  environment = paste0("E", 1:3),
                  stringsAsFactors = FALSE)
df$yield <- rnorm(nrow(df), 5, 1)
am2 <- fit_ammi(df, response = "yield")
```
