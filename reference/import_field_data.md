# Import Field Trial Data

Reads field trial data from a variety of file formats (CSV, TSV, Excel,
GeoJSON, Shapefile) with automatic type detection, missing-value
standardisation, and optional spatial object creation.

## Usage

``` r
import_field_data(file, sheet = 1, na_strings = c("NA", "", ".", "N/A"), ...)
```

## Arguments

- file:

  Character. Path to the data file. Supported extensions: `.csv`,
  `.tsv`, `.txt` (delimited text), `.xlsx`, `.xls` (Excel), `.geojson`,
  `.json` (GeoJSON), `.shp` (Shapefile).

- sheet:

  Integer or character. Sheet index or name for Excel files (default
  `1`).

- na_strings:

  Character vector of strings to treat as `NA` (default
  `c("NA", "", ".", "N/A")`).

- ...:

  Additional arguments forwarded to the underlying reader
  ([`readr::read_delim()`](https://readr.tidyverse.org/reference/read_delim.html),
  [`readxl::read_excel()`](https://readxl.tidyverse.org/reference/read_excel.html),
  or
  [`sf::st_read()`](https://r-spatial.github.io/sf/reference/st_read.html)).

## Value

For delimited and Excel files: a
[`tibble`](https://tibble.tidyverse.org/reference/tibble.html) with an
`"agristat_metadata"` attribute (a data frame of column types). Columns
are coerced to numeric where possible; columns matching common date
patterns are parsed as `Date`; remaining character columns are left as
character.

For spatial files (GeoJSON, Shapefile): an `sf` object.

## See also

[`check_assumptions()`](https://lunganlungpg.github.io/agribiostat/reference/check_assumptions.md),
[`declare_hypothesis()`](https://lunganlungpg.github.io/agribiostat/reference/declare_hypothesis.md)

## Examples

``` r
# Write a temporary CSV and import it
tmp <- tempfile(fileext = ".csv")
write.csv(
  data.frame(plot = 1:4, yield = c(3.2, 4.1, 3.8, 4.5), trt = c("A","B","A","B")),
  tmp, row.names = FALSE
)
df <- import_field_data(tmp)
print(df)
#> # A tibble: 4 × 3
#>    plot yield trt  
#>   <dbl> <dbl> <chr>
#> 1     1   3.2 A    
#> 2     2   4.1 B    
#> 3     3   3.8 A    
#> 4     4   4.5 B    
attr(df, "agristat_metadata")
#>       column      type n_missing
#> plot    plot   numeric         0
#> yield  yield   numeric         0
#> trt      trt character         0
```
