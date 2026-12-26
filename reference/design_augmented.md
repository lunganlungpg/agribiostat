# Generate an Augmented Field Design

Creates an augmented randomised complete block design suitable for
evaluating a large number of unreplicated test lines alongside
replicated check genotypes.

## Usage

``` r
design_augmented(
  test_genotypes,
  check_genotypes,
  replicates_checks = 2L,
  seed = NULL
)
```

## Arguments

- test_genotypes:

  Character vector. Names of unreplicated test lines.

- check_genotypes:

  Character vector. Names of replicated check genotypes (\>= 1).

- replicates_checks:

  Integer. Number of complete blocks. Each check genotype appears once
  per block.

- seed:

  Integer or `NULL`. Random seed for reproducibility.

## Value

A [`data.frame()`](https://rdrr.io/r/base/data.frame.html) with columns:

- block:

  Block number (integer).

- plot_id:

  Sequential plot identifier (integer).

- genotype:

  Genotype name (character).

- type:

  `"check"` or `"test"`.

## Details

In an augmented design:

- Each **check** genotype appears in every block (replicated
  `replicates_checks` times, i.e., once per block when
  `replicates_checks` = number of blocks).

- Each **test** genotype appears in exactly one block (unreplicated).

Checks and test lines are placed in one random order within each block,
and the test lines are spread over the blocks as evenly as their number
allows.

## References

Federer, W. T. (1956). Augmented (or Hoonuiaku) designs. *Hawaiian
Planters' Record*, 55, 191–208.

## See also

[`design_alpha_lattice()`](https://lunganlungpg.github.io/agribiostat/reference/design_alpha_lattice.md),
[`design_incomplete_block()`](https://lunganlungpg.github.io/agribiostat/reference/design_incomplete_block.md)

## Examples

``` r
tests  <- paste0("T", 1:12)
checks <- c("Check1", "Check2", "Check3")
d <- design_augmented(tests, checks, replicates_checks = 4L, seed = 7L)
table(d$type)
#> 
#> check  test 
#>    12    12 
```
