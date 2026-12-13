# Print a `hypothesis` Object

Displays the null and alternative hypothesis statements together with
the significance level.

## Usage

``` r
# S3 method for class 'hypothesis'
print(x, ...)
```

## Arguments

- x:

  An object of class `"hypothesis"`.

- ...:

  Further arguments passed to or from other methods (ignored).

## Value

Returns `x` invisibly.

## Examples

``` r
h <- declare_hypothesis("No effect", "There is an effect", alpha = 0.01)
print(h)
#> Hypothesis
#> ----------------------------------------
#> H₀: No effect
#> H₁: There is an effect
#> Significance level (α = 0.01)
```
