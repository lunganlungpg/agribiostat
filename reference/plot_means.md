# Bar/Point Plot with Significance Letters

Creates a publication-ready ggplot2 bar chart (or point chart) of
treatment means with DMRT/Tukey significance letters and error bars.

## Usage

``` r
plot_means(
  x,
  type = c("bar", "point"),
  y_label = "Mean",
  x_label = "Treatment",
  title = NULL,
  show_letters = TRUE,
  error_type = c("se", "ci"),
  mse = NULL,
  n_rep = NULL,
  fill_color = "steelblue",
  ...
)
```

## Arguments

- x:

  A `mean_separation_result` object (from
  [`mean_separation()`](https://lunganlungpg.github.io/agribiostat/reference/mean_separation.md)),
  a `dmrt_result` object (from
  [`dmrt()`](https://lunganlungpg.github.io/agribiostat/reference/dmrt.md)),
  or a data frame with at least columns `treatment`, `mean`, and
  optionally `letters`, `se`.

- type:

  Plot type: `"bar"` (default) or `"point"`.

- y_label:

  Character; y-axis label. Default `"Mean"`.

- x_label:

  Character; x-axis label. Default `"Treatment"`.

- title:

  Character; plot title.

- show_letters:

  Logical; whether to display significance letters (default `TRUE`).

- error_type:

  Character; type of error bar: `"se"` (standard error, default) or
  `"ci"` (95% confidence interval).

- mse:

  Numeric MSE used to compute SE bars when `x` is a
  `mean_separation_result` and the original data are not available.

- n_rep:

  Integer replication count for SE calculation.

- fill_color:

  Character; bar fill colour (default `"steelblue"`).

- ...:

  Additional arguments (currently unused).

## Value

A `ggplot2` object.

## Examples

``` r
set.seed(42)
dat <- data.frame(
  y = c(rnorm(5, 10), rnorm(5, 12), rnorm(5, 14)),
  trt = factor(rep(c("A", "B", "C"), each = 5))
)
fit <- aov(y ~ trt, data = dat)
res <- mean_separation(fit, method = "dmrt")
p <- plot_means(res)
print(p)

```
