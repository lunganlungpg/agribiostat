# Generate a General Incomplete Block Design (BIBD)

Creates a Balanced Incomplete Block Design (BIBD) for a user-supplied
vector of genotype names. In a BIBD every pair of treatments appears
together in the same block the same number of times (\\\lambda\\ times).

## Usage

``` r
design_incomplete_block(genotypes, block_size, replicates, seed = NULL)
```

## Arguments

- genotypes:

  Character vector of genotype names.

- block_size:

  Integer. Number of plots per block (\\k\\). Must be \<
  `length(genotypes)`.

- replicates:

  Integer. Number of times each genotype appears across all blocks
  (\\r\\).

- seed:

  Integer or `NULL`. Random seed for reproducibility.

## Value

An S3 object of class `field_design` with components:

- layout:

  Data frame with columns `block`, `plot_id`, `genotype`.

- design_type:

  `"BIBD"`.

- parameters:

  Named list with `v`, `k`, `r`, `b`, `lambda`.

- seed:

  The seed used.

## Details

The function generates an approximate BIBD by randomising genotype
assignments to blocks while meeting the replication constraint. Exact
BIBD balance (equal \\\lambda\\) is achieved when \\r(k-1) =
\lambda(v-1)\\.

## References

Cochran, W. G., & Cox, G. M. (1957). *Experimental Designs* (2nd ed.).
Wiley.

## See also

[`design_alpha_lattice()`](https://lunganlungpg.github.io/agribiostat/reference/design_alpha_lattice.md),
[`design_augmented()`](https://lunganlungpg.github.io/agribiostat/reference/design_augmented.md)

## Examples

``` r
genos <- paste0("G", 1:7)
d <- design_incomplete_block(genos, block_size = 3L, replicates = 3L,
                             seed = 1L)
d$layout
#>    block plot_id genotype
#> 1      1       1       G4
#> 2      1       2       G7
#> 3      1       3       G1
#> 4      2       4       G2
#> 5      2       5       G4
#> 6      2       6       G7
#> 7      3       7       G4
#> 8      3       8       G3
#> 9      3       9       G3
#> 10     4      10       G5
#> 11     4      11       G5
#> 12     4      12       G2
#> 13     5      13       G6
#> 14     5      14       G2
#> 15     5      15       G1
#> 16     6      16       G5
#> 17     6      17       G3
#> 18     6      18       G1
#> 19     7      19       G7
#> 20     7      20       G6
#> 21     7      21       G6
```
