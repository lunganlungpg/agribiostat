# Export a Results Table in Various Formats

Converts an agristat result object into a formatted table suitable for
inclusion in a thesis, report, or publication. Supported output formats
are Markdown, HTML, LaTeX, and CSV.

## Usage

``` r
export_results_table(
  results_obj,
  format = "markdown",
  file = NULL,
  digits = 4L,
  stars = TRUE
)
```

## Arguments

- results_obj:

  A result object. Accepted classes:

  `agristat_aov`

  :   ANOVA table (Source, Df, SS, MS, F, p).

  `ammi_result`

  :   AMMI variance partitioning table.

  `gwas_result`

  :   Top-SNP summary table.

  `dmrt_result`, `tukey_result`, `tukey_hsd_result`, `dunnett_result`, `mean_separation_result`

  :   Means and letter groupings.

- format:

  Character. One of `"markdown"` (default), `"html"`, `"latex"`, or
  `"csv"`.

- file:

  Character or `NULL` (default). If a file path is supplied the table is
  written to that file; otherwise the formatted string is returned.

- digits:

  Integer. Number of significant digits for numeric columns (default
  `4`).

- stars:

  Logical. If `TRUE` (default) significance stars are appended to
  p-value columns where applicable.

## Value

A character string containing the formatted table, or `NULL` (invisibly)
if `file` is specified.

## See also

[`generate_methods_text()`](https://lunganlungpg.github.io/agribiostat/reference/generate_methods_text.md),
[`compile_report()`](https://lunganlungpg.github.io/agribiostat/reference/compile_report.md)

## Examples

``` r
set.seed(1)
d   <- design_crd(c("A", "B", "C"), replicates = 5L, seed = 1L)
dat <- d$layout
dat$yield <- rnorm(nrow(dat), mean = 4)
res <- analyze_design(d, response = "yield", data = dat)
cat(export_results_table(res))
#> | Source      | Df | SS    | MS    | F value | p value | Sig. |
#> | ----------- | -- | ----- | ----- | ------- | ------- | ---- |
#> | treatment   |  2 |  3.41 | 1.705 | 1.604   | 0.2414  | ns   |
#> | Residuals   | 12 | 12.76 | 1.063 | NA      | NA      |      |
```
