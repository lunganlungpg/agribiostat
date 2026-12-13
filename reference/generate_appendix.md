# Generate an Appendix Section

Produces a structured appendix comprising a data summary, optional
assumption tests (Shapiro-Wilk normality test on residuals), and a
raw-data table summary. All text is formatted in Markdown.

## Usage

``` r
generate_appendix(data, design_obj = NULL, analysis_obj = NULL)
```

## Arguments

- data:

  A `data.frame` of raw field/experimental data.

- design_obj:

  Optional. A field design object used to contextualise the appendix
  header.

- analysis_obj:

  Optional. An `agristat_aov` object. When provided, residuals are
  extracted and tested for normality.

## Value

An S3 object of class `"appendix"` with components:

- `sections`:

  Named list of Markdown-formatted character strings: `data_summary`,
  `assumption_tests`, and `raw_data_table`.

- `tables`:

  Named list of data frames: `descriptive_stats` and (if `analysis_obj`
  provided) `normality_test`.

- `n_obs`:

  Integer. Number of observations in `data`.

- `n_missing`:

  Integer. Total count of `NA` values in `data`.

## See also

[`compile_report()`](https://lunganlungpg.github.io/agribiostat/reference/compile_report.md),
[`generate_methods_text()`](https://lunganlungpg.github.io/agribiostat/reference/generate_methods_text.md)

## Examples

``` r
set.seed(42)
dat <- data.frame(
  yield = rnorm(20, 5, 1),
  trt   = rep(c("A", "B", "C", "D"), each = 5)
)
app <- generate_appendix(dat)
cat(app$sections$data_summary)
#> ## Appendix A: Data Summary
#> 
#> **Total observations:** 20  
#> **Total missing values:** 0  
#> 
#> ### Descriptive Statistics
#> 
#> | Variable | N  | Missing | Mean  | SD    | Min   | Max   |
#> | -------- | -- | ------- | ----- | ----- | ----- | ----- |
#> | yield    | 20 | 0       | 5.192 | 1.313 | 2.344 | 7.287 |
```
