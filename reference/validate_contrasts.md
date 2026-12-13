# Validate Orthogonality of a Contrast Matrix

Checks whether the rows of a contrast matrix satisfy the two conditions
for orthogonality: (1) each row sums to zero, and (2) the inner product
of any two distinct rows is zero.

## Usage

``` r
validate_contrasts(contrast_matrix, tol = 1e-08)
```

## Arguments

- contrast_matrix:

  A numeric matrix with one contrast per row.

- tol:

  Numerical tolerance for zero-checking (default `1e-8`).

## Value

A single logical value: `TRUE` if all conditions are met, `FALSE`
otherwise. Diagnostic messages are printed via
[`message()`](https://rdrr.io/r/base/message.html).

## Examples

``` r
cmat <- rbind(
  c( 1,  1, -1, -1),
  c( 1, -1,  0,  0),
  c( 0,  0,  1, -1)
)
validate_contrasts(cmat)
#> [1] TRUE

# Non-orthogonal example
bad <- rbind(c(1, -1, 0), c(1, 0, -1))
validate_contrasts(bad)
#> Rows 1 and 2 are not orthogonal (inner product = 1.000000).
#> [1] FALSE
```
