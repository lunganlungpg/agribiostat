# Assign Significance Letters to Ordered Means

Implements the letter-assignment algorithm for mean separation tests
(DMRT, Tukey, etc.). Means that are not significantly different share a
letter. The algorithm scans through ordered means and assigns the next
available letter whenever a significant difference is found.

## Usage

``` r
assign_letters(sorted_means, critical_ranges)
```

## Arguments

- sorted_means:

  Named numeric vector of means **sorted in decreasing order**. Names
  are the treatment labels.

- critical_ranges:

  Named numeric vector of critical range values \\R_p\\ for \\p = 2, 3,
  \ldots, k\\. Names must be `"R2"`, `"R3"`, …, `"Rk"`. Produced by
  [`dmrt()`](https://lunganlungpg.github.io/agribiostat/reference/dmrt.md).

## Value

A character vector of significance letters, same length and names as
`sorted_means`.

## Details

The algorithm follows these steps:

1.  Begin with letter `"a"`.

2.  For the highest mean, try to extend the current letter group to
    include subsequent means. A mean joins the current group if the
    range (highest − current) \\\<\\ \\R_p\\ for the appropriate span
    \\p\\.

3.  When a significant difference is found, start a new letter.

4.  A treatment may carry multiple letters if it is not significantly
    different from treatments in two separate groups.

## Examples

``` r
means_sorted <- c(A = 14.8, C = 12.5, D = 11.0, B = 10.2)
cr <- c(R2 = 2.1, R3 = 2.3, R4 = 2.4)
assign_letters(means_sorted, cr)
#>   A   C   D   B 
#> "a" "b" "b" "c" 
```
