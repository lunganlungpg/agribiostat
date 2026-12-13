# Generate a Completely Randomised Design (CRD)

Creates a randomised plot layout for a **Completely Randomised Design**
(CRD) in which treatments are assigned to experimental units with no
blocking. This is the simplest experimental design and assumes
homogeneous experimental material.

## Usage

``` r
design_crd(treatments, replicates, seed = NULL)
```

## Arguments

- treatments:

  Character or numeric vector of treatment labels. Must have at least 2
  unique values.

- replicates:

  Positive integer. Number of replicates (experimental units) per
  treatment.

- seed:

  Integer or `NULL`. Random seed for reproducibility. Default `NULL`
  uses the current RNG state.

## Value

An S3 object of class `c("crd_design", "field_design")` with a `layout`
data frame containing columns:

- `plot_id`:

  Integer plot number (sequential).

- `treatment`:

  Treatment label.

- `block`:

  Always `NA` for CRD.

- `row`:

  Integer row position in the field.

- `column`:

  Integer column position in the field.

## Details

The statistical model for CRD is: \$\$y\_{ij} = \mu + \tau_i +
\varepsilon\_{ij}\$\$ where \\\mu\\ is the overall mean, \\\tau_i\\ is
the \\i\\-th treatment effect, and \\\varepsilon\_{ij} \sim N(0,
\sigma^2)\\.

## See also

[`design_rcbd()`](https://lunganlungpg.github.io/agribiostat/reference/design_rcbd.md),
[`design_factorial()`](https://lunganlungpg.github.io/agribiostat/reference/design_factorial.md),
[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md),
[`plot_field_layout()`](https://lunganlungpg.github.io/agribiostat/reference/plot_field_layout.md)

## Examples

``` r
# Three treatments, four replicates each
d <- design_crd(
  treatments = c("Control", "Low-N", "High-N"),
  replicates = 4L,
  seed       = 42L
)
print(d)
#> Field Design: CRD
#>   Treatments  : 3 (Control, Low-N, High-N)
#>   Blocks      : NA
#>   Replications: 4
#>   Plots       : 12
#>   Seed        : 42
head(d$layout)
#>   plot_id treatment block row column
#> 1       1   Control  <NA>   1      1
#> 2       2     Low-N  <NA>   1      2
#> 3       3    High-N  <NA>   1      3
#> 4       4    High-N  <NA>   1      4
#> 5       5     Low-N  <NA>   2      1
#> 6       6   Control  <NA>   2      2
```
