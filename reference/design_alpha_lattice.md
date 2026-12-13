# Generate an Alpha-Lattice (Resolvable Incomplete Block) Design

Constructs an alpha-lattice field design suitable for large trials with
many genotypes (typically \> 100). The design is resolvable: each
replicate contains every genotype exactly once, distributed across
incomplete blocks of equal size.

## Usage

``` r
design_alpha_lattice(num_genotypes, block_size, replicates, seed = NULL)
```

## Arguments

- num_genotypes:

  Integer. Total number of genotypes to evaluate (\>= 4).

- block_size:

  Integer. Number of plots per incomplete block. Must divide
  `num_genotypes` evenly.

- replicates:

  Integer. Number of complete replicates (\>= 2).

- seed:

  Integer or `NULL`. Random seed for reproducibility.

## Value

A [`data.frame()`](https://rdrr.io/r/base/data.frame.html) with columns:

- rep:

  Replicate number (integer).

- block:

  Incomplete block number within replicate (integer).

- plot_id:

  Sequential plot identifier across the whole trial.

- genotype:

  Genotype label (character, "G001", "G002", ...).

## Details

An alpha-lattice is a resolvable Balanced Incomplete Block Design (BIBD)
where:

- \\v\\ = number of genotypes,

- \\k\\ = block size (must divide \\v\\),

- \\r\\ = number of replicates,

- blocks per replicate = \\v / k\\.

## References

Patterson, H. D., & Williams, E. R. (1976). A new class of resolvable
incomplete block designs. *Biometrika*, 63(1), 83–92.

## See also

[`design_incomplete_block()`](https://lunganlungpg.github.io/agribiostat/reference/design_incomplete_block.md),
[`design_augmented()`](https://lunganlungpg.github.io/agribiostat/reference/design_augmented.md)

## Examples

``` r
# 20 genotypes, block size 4, 3 replicates
d <- design_alpha_lattice(20L, 4L, 3L, seed = 42L)
head(d)
#>   rep block plot_id genotype
#> 1   1     1       1     G017
#> 2   1     1       2     G005
#> 3   1     1       3     G001
#> 4   1     1       4     G010
#> 5   1     2       5     G004
#> 6   1     2       6     G002
nrow(d) # 20 * 3 = 60
#> [1] 60
```
