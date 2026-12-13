# Format Contrast Output for Display

Converts a `contrast_result` object into a neatly formatted character
string suitable for inclusion in reports or vignettes.

## Usage

``` r
format_contrast_output(contrast_result, digits = 4, alpha = 0.05)
```

## Arguments

- contrast_result:

  A `contrast_result` object from
  [`test_contrasts()`](https://lunganlungpg.github.io/agribiostat/reference/test_contrasts.md).

- digits:

  Integer; number of decimal places (default `4`).

- alpha:

  Significance level for marking significance (default `0.05`).

## Value

A character string (invisibly) with a formatted table. The string is
also printed to the console.

## Examples

``` r
set.seed(7)
dat <- data.frame(
  y = c(rnorm(4, 10), rnorm(4, 12), rnorm(4, 14), rnorm(4, 11)),
  trt = factor(rep(c("A", "B", "C", "D"), each = 4))
)
fit <- aov(y ~ trt, data = dat)
cmat <- rbind(
  "A+B vs C+D" = c( 1,  1, -1, -1),
  "A vs B"     = c( 1, -1,  0,  0),
  "C vs D"     = c( 0,  0,  1, -1)
)
res <- test_contrasts(fit, cmat)
format_contrast_output(res)
#> 
#> Orthogonal Contrasts
#> ---------------------------------------------------------------
#> Contrast                     SS   df          F    p-value  Sig
#> ---------------------------------------------------------------
#> A+B vs C+D              35.0715    1    24.3856     0.0003    *
#> A vs B                   5.6605    1     3.9358     0.0706     
#> C vs D                  19.3665    1    13.4657     0.0032    *
#> ---------------------------------------------------------------
#> Orthogonal: TRUE
```
