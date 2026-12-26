# Generate an Incomplete Block Design, Balanced Where Possible (BIBD)

Creates an incomplete block design for a user-supplied vector of
genotype names, balanced (BIBD) if the numbers allow it and a design is
found. In a BIBD every pair of treatments appears together in the same
block the same number of times (\\\lambda\\ times).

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

  `"BIBD"`, or `"IBD"` if the design is not balanced.

- parameters:

  Named list with `v`, `k`, `r`, `b`, `lambda` and `concurrence`, the
  smallest and largest number of blocks shared by two genotypes.

- seed:

  The seed used.

## Details

A BIBD needs a whole number \\\lambda = r(k-1)/(v-1)\\. The function
looks for a cyclic design, an affine plane or all combinations, and
otherwise improves a design by exchanging genotypes between blocks. No
genotype is ever twice in one block. If no balanced design exists or is
found, the most even design is returned with a message, and
`design_type` is `"IBD"`.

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
#> 1      1       1       G7
#> 2      1       2       G6
#> 3      1       3       G1
#> 4      2       4       G5
#> 5      2       5       G2
#> 6      2       6       G1
#> 7      3       7       G1
#> 8      3       8       G4
#> 9      3       9       G3
#> 10     4      10       G5
#> 11     4      11       G7
#> 12     4      12       G3
#> 13     5      13       G4
#> 14     5      14       G7
#> 15     5      15       G2
#> 16     6      16       G2
#> 17     6      17       G3
#> 18     6      18       G6
#> 19     7      19       G4
#> 20     7      20       G6
#> 21     7      21       G5
```
