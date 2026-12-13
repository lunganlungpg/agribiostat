# Summarise a `hypothesis` Object

Prints a detailed summary of the hypothesis including the declaration
date and time.

## Usage

``` r
# S3 method for class 'hypothesis'
summary(object, ...)
```

## Arguments

- object:

  An object of class `"hypothesis"`.

- ...:

  Further arguments passed to or from other methods (ignored).

## Value

Returns `object` invisibly.

## Examples

``` r
h <- declare_hypothesis("No effect", "There is an effect")
summary(h)
#> Hypothesis
#> ----------------------------------------
#> H₀: No effect
#> H₁: There is an effect
#> Significance level (α = 0.05)
#> Declared: 2026-12-13 12:54:30
```
