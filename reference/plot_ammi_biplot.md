# AMMI Biplot

Produces a ggplot2 biplot of AMMI scores and loadings, showing genotype
scores and environment vectors radiating from the origin.

## Usage

``` r
plot_ammi_biplot(x, pc_x = 1L, pc_y = 2L, label_size = 3, arrow_length = 1)
```

## Arguments

- x:

  An `ammi_result` object returned by
  [`fit_ammi()`](https://lunganlungpg.github.io/agribiostat/reference/fit_ammi.md).

- pc_x:

  Integer. IPCA axis for the x-axis (default `1L`).

- pc_y:

  Integer. IPCA axis for the y-axis (default `2L`).

- label_size:

  Numeric. Text label size (default `3`).

- arrow_length:

  Numeric. Length multiplier for environment arrows (default `1`).

## Value

A `ggplot` object.

## See also

[`fit_ammi()`](https://lunganlungpg.github.io/agribiostat/reference/fit_ammi.md)

## Examples

``` r
set.seed(3)
df <- expand.grid(genotype     = paste0("G", 1:5),
                  environment  = paste0("E", 1:4),
                  stringsAsFactors = FALSE)
df$yield <- rnorm(nrow(df), 5, 1.5)
am <- fit_ammi(df, response = "yield")
p  <- plot_ammi_biplot(am)
# print(p)  # display in interactive session
```
