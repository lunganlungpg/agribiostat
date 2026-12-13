# Get the Error Structure of a Design

Returns the theoretical error strata of a design: one entry per stratum,
each with its degrees of freedom and the effects it is used to test. A
split-plot has two strata (`whole_plot_error` and `sub_plot_error`),
which is the whole point: test whole-plot factors against the whole-plot
error, not the (smaller, friendlier, wrong) sub-plot error.

## Usage

``` r
get_error_structure(design)
```

## Arguments

- design:

  A `field_design` object.

## Value

A named list of error strata.

## See also

[`compute_error_terms()`](https://lunganlungpg.github.io/agribiostat/reference/compute_error_terms.md),
[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md)

## Examples

``` r
d <- design_split_plot(c("I+", "I-"), c("V1", "V2", "V3"),
                       blocks = 4L, seed = 1L)
str(get_error_structure(d))
#> List of 2
#>  $ whole_plot_error:List of 2
#>   ..$ df         : int 4
#>   ..$ description: chr "Error(block:whole_plot_factor)"
#>  $ sub_plot_error  :List of 2
#>   ..$ df         : int 16
#>   ..$ description: chr "Error(whole_plot_id:sub_plot_factor)"
```
