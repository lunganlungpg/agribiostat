# Extract Bootstrap Support Values

Returns support percentages for all internal nodes as a named numeric
vector.

## Usage

``` r
extract_bootstrap_values(bootstrap)
```

## Arguments

- bootstrap:

  A `bootstrap_result` object from
  [`bootstrap_tree()`](https://lunganlungpg.github.io/agribiostat/reference/bootstrap_tree.md).

## Value

Named numeric vector (names are node numbers as characters).

## Examples

``` r
if (FALSE) { # \dontrun{
  bs <- bootstrap_tree(aln, num_replicates = 10, seed = 1)
  extract_bootstrap_values(bs)
} # }
```
