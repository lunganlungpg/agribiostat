# Compute a Pairwise Distance Matrix

Wrapper around the internal distance computation, exposed for direct
use.

## Usage

``` r
compute_distance_matrix(aln_mat, seq_type, method = "JC69")
```

## Arguments

- aln_mat:

  Character matrix (sequences x positions) as returned in
  `aligned_sequences$alignment_matrix`.

- seq_type:

  Character. `"nucleotide"` or `"protein"`.

- method:

  Character. Distance model: `"JC69"` (default), `"raw"`, or any model
  supported by
  [`phangorn::dist.ml()`](https://klausvigo.github.io/phangorn/reference/dist.hamming.html).

## Value

A symmetric numeric distance matrix with row and column names.

## Examples

``` r
mat <- matrix(c("A","T","G","C","A","T","G","C",
                 "A","C","G","T","A","C","G","T"),
              nrow = 2, byrow = TRUE,
              dimnames = list(c("s1","s2"), NULL))
compute_distance_matrix(mat, "nucleotide", "JC69")
#>           s1        s2
#> s1 0.0000000 0.8239592
#> s2 0.8239592 0.0000000
```
