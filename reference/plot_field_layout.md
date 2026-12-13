# Plot a Field Layout

Produces a **ggplot2** tile plot showing the spatial arrangement of
treatments across rows and columns of the field. Plots are coloured by
treatment and labelled with their `plot_id`.

## Usage

``` r
plot_field_layout(
  design,
  title = NULL,
  label_col = "plot_id",
  fill_col = "treatment"
)
```

## Arguments

- design:

  A `field_design` object.

- title:

  Character. Optional plot title. Default uses the design type.

- label_col:

  Character. Column from `design$layout` to use as tile labels (default
  `"plot_id"`).

- fill_col:

  Character. Column to use for fill colour (default `"treatment"`).

## Value

A `ggplot` object.

## See also

[`design_crd()`](https://lunganlungpg.github.io/agribiostat/reference/design_crd.md),
[`design_rcbd()`](https://lunganlungpg.github.io/agribiostat/reference/design_rcbd.md),
[`plot_anova_diagnostics()`](https://lunganlungpg.github.io/agribiostat/reference/plot_anova_diagnostics.md)

## Examples

``` r
d <- design_rcbd(c("A", "B", "C", "D"), blocks = 3L, seed = 1L)
p <- plot_field_layout(d)
print(p)

```
