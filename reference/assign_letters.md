# Assign Significance Letters to Ordered Means

Implements the letter-assignment algorithm for mean separation tests
(DMRT, Tukey, etc.). Means that are not significantly different share a
letter. Two means share a letter if, and only if, they are not
significantly different.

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

Two means that span \\p\\ ordered means differ significantly if their
range is at least \\R_p\\. A pair that lies inside a wider group without
a significant range is not declared different (Duncan's rule). The
letters are then found by
[`assign_letters_from_matrix()`](https://lunganlungpg.github.io/agribiostat/reference/assign_letters_from_matrix.md).

## Examples

``` r
means_sorted <- c(A = 14.8, C = 12.5, D = 11.0, B = 10.2)
cr <- c(R2 = 2.1, R3 = 2.3, R4 = 2.4)
assign_letters(means_sorted, cr)
#>    A    C    D    B 
#>  "a"  "b" "bc"  "c" 
```
