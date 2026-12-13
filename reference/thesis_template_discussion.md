# Discussion-Section Thesis Template

Returns a professional academic **discussion section** template. Use
[`fill_template()`](https://lunganlungpg.github.io/agribiostat/reference/fill_template.md)
to substitute placeholders.

## Usage

``` r
thesis_template_discussion(topic = "crop_yield", include_limitations = TRUE)
```

## Arguments

- topic:

  Character. Topic label used in contextual language. Default
  `"crop_yield"`.

- include_limitations:

  Logical. If `TRUE` (default) a limitations subsection is included.

## Value

An S3 object of class `"thesis_template"` with components: `text`,
`placeholders`, `section` (`"discussion"`).

## See also

[`thesis_template_results()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_results.md),
[`fill_template()`](https://lunganlungpg.github.io/agribiostat/reference/fill_template.md)

## Examples

``` r
tmpl <- thesis_template_discussion(topic = "crop_yield")
tmpl$placeholders
#> [1] "key_findings"          "comparison_literature" "implications"         
#> [4] "conclusion"            "limitations"          
```
