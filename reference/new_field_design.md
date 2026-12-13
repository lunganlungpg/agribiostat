# Internal Constructor for field_design Objects

Creates the canonical S3 `"field_design"` list structure shared by all
design generator functions. End users should call the public functions
such as
[`design_crd()`](https://lunganlungpg.github.io/agribiostat/reference/design_crd.md),
[`design_rcbd()`](https://lunganlungpg.github.io/agribiostat/reference/design_rcbd.md),
etc.

## Usage

``` r
new_field_design(
  design_type,
  treatments,
  blocks = NA_integer_,
  replications = NA_integer_,
  randomization_seed = NULL,
  layout = NULL,
  metadata = list(),
  error_structure = list()
)
```

## Arguments

- design_type:

  Character. One of `"CRD"`, `"RCBD"`, `"factorial"`, `"split_plot"`,
  `"split_split_plot"`, `"strip_plot"`, `"latin_square"`.

- treatments:

  Character or numeric vector of treatment labels.

- blocks:

  Integer. Number of blocks (NA for CRD).

- replications:

  Integer. Number of replications.

- randomization_seed:

  Integer or NULL. Seed used for randomisation.

- layout:

  A data frame containing the plot-level layout.

- metadata:

  Named list of additional design metadata.

- error_structure:

  Named list describing the error strata.

## Value

A list of class `c("<design_type>_design", "field_design")`.
