# Generate a Randomised Complete Block Design (RCBD)

Creates a randomised plot layout for a **Randomised Complete Block
Design** (RCBD) in which each block contains exactly one complete set of
treatments, randomised independently within each block. Blocks account
for a known source of field variation (e.g., soil gradient, topography).

## Usage

``` r
design_rcbd(treatments, blocks, seed = NULL)
```

## Arguments

- treatments:

  Character or numeric vector of treatment labels.

- blocks:

  Positive integer. Number of complete blocks.

- seed:

  Integer or `NULL`. Random seed.

## Value

An S3 object of class `c("rcbd_design", "field_design")` with a `layout`
data frame with columns: `plot_id`, `treatment`, `block`, `row`,
`column`.

## Details

The statistical model for RCBD is: \$\$y\_{ij} = \mu + \tau_i +
\beta_j + \varepsilon\_{ij}\$\$ where \\\beta_j\\ is the \\j\\-th block
effect.

## See also

[`design_crd()`](https://lunganlungpg.github.io/agribiostat/reference/design_crd.md),
[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md),
[`plot_field_layout()`](https://lunganlungpg.github.io/agribiostat/reference/plot_field_layout.md)

## Examples

``` r
d <- design_rcbd(
  treatments = c("V1", "V2", "V3", "V4"),
  blocks     = 3L,
  seed       = 7L
)
print(d)
#> Field Design: RCBD
#>   Treatments  : 4 (V1, V2, V3, V4)
#>   Blocks      : 3
#>   Replications: 3
#>   Plots       : 12
#>   Seed        : 7
head(d$layout, 8)
#>   plot_id treatment block row column
#> 1       1        V2     1   1      1
#> 2       2        V3     1   1      2
#> 3       3        V1     1   1      3
#> 4       4        V4     1   1      4
#> 5       5        V3     2   2      1
#> 6       6        V2     2   2      2
#> 7       7        V1     2   2      3
#> 8       8        V4     2   2      4
```
