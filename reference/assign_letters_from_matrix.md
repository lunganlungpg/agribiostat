# Assign Letters from a Significance Matrix

Alternative letter-assignment entry point used internally by Tukey HSD.
Given a matrix where `sig_mat[i, j] = TRUE` means treatments `i` and `j`
are significantly different, produces a letter vector. Two treatments
share a letter if, and only if, they are not significantly different.

## Usage

``` r
assign_letters_from_matrix(sorted_names, sig_mat)
```

## Arguments

- sorted_names:

  Character vector of treatment names (sorted by mean, decreasing).

- sig_mat:

  Logical matrix (k x k) of significance indicators, with row and column
  names equal to `sorted_names`.

## Value

A named character vector of significance letters.

## References

Piepho, H.-P. (2004). An algorithm for a letter-based representation of
all-pairwise comparisons. *Journal of Computational and Graphical
Statistics*, 13(2), 456-466.
