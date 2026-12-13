# Tukey HSD Interval Plot

Creates a ggplot2 interval plot showing all pairwise Tukey HSD
confidence intervals, with significant comparisons highlighted.

## Usage

``` r
plot_tukey(
  x,
  title = "Tukey HSD Pairwise Comparisons",
  sig_color = "firebrick",
  ns_color = "grey50",
  ...
)
```

## Arguments

- x:

  A `tukey_result` object from
  [`tukey_hsd()`](https://lunganlungpg.github.io/agribiostat/reference/tukey_hsd.md).

- title:

  Character; plot title. Default `"Tukey HSD Pairwise Comparisons"`.

- sig_color:

  Colour for significant comparisons (default `"firebrick"`).

- ns_color:

  Colour for non-significant comparisons (default `"grey50"`).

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
tres <- tukey_hsd(fit)
p <- plot_tukey(tres)
print(p)

```
