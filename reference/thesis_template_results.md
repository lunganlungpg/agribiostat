# Results-Section Thesis Template

Returns a professional academic **results section** template for a given
analysis type. Use
[`fill_template()`](https://lunganlungpg.github.io/agribiostat/reference/fill_template.md)
to substitute the placeholders.

## Usage

``` r
thesis_template_results(analysis_type = "anova", include_posthoc = TRUE)
```

## Arguments

- analysis_type:

  Character. One of `"anova"` (default), `"mixed"`, or `"gwas"`.

- include_posthoc:

  Logical. If `TRUE` (default) the template includes a paragraph for
  mean-separation results.

## Value

An S3 object of class `"thesis_template"` with components: `text`,
`placeholders`, `section` (`"results"`).

## See also

[`thesis_template_methods()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_methods.md),
[`fill_template()`](https://lunganlungpg.github.io/agribiostat/reference/fill_template.md)

## Examples

``` r
tmpl <- thesis_template_results()
tmpl$placeholders
#>  [1] "anova_significance" "response_variable"  "table_number"      
#>  [4] "anova_table"        "min_mean"           "max_mean"          
#>  [7] "means_letters"      "figure_number"      "figure_caption"    
#> [10] "interpretation"    
```
