# Compile a Complete Statistical Analysis Report

Assembles a collection of report components (methods text, results
tables, figures, appendix) into a single document. If the **rmarkdown**
package is available the document is rendered to the requested output
format; otherwise a plain Markdown (`.md`) file is written.

## Usage

``` r
compile_report(
  methods_text_obj = NULL,
  results_tables = NULL,
  figures = NULL,
  appendix_obj = NULL,
  output_file,
  template = "html",
  title = "Statistical Analysis Report",
  author = NULL,
  date = NULL
)
```

## Arguments

- methods_text_obj:

  Optional. A `methods_text` object from
  [`generate_methods_text()`](https://lunganlungpg.github.io/agribiostat/reference/generate_methods_text.md).

- results_tables:

  Optional. A named list of character strings (formatted tables) or
  result objects. Each element is included as a section.

- figures:

  Optional. A character vector of file paths to figures that have been
  saved with
  [`export_figure()`](https://lunganlungpg.github.io/agribiostat/reference/export_figure.md).
  Each path is embedded as an image link.

- appendix_obj:

  Optional. An `appendix` object from
  [`generate_appendix()`](https://lunganlungpg.github.io/agribiostat/reference/generate_appendix.md).

- output_file:

  Character. Path for the output file (without extension; the
  appropriate extension is appended).

- template:

  Character. One of `"html"` (default), `"pdf"`, or `"word"`.

- title:

  Character. Report title (default `"Statistical Analysis Report"`).

- author:

  Character or `NULL`. Author name for the YAML front-matter.

- date:

  Character or `NULL`. Date string; defaults to today's date.

## Value

Invisibly, a named list with elements:

- `output_file`:

  Path to the rendered/written file.

- `format`:

  Format string used (`"html"`, `"pdf"`, or `"word"`).

- `sections_included`:

  Character vector of sections written.

## See also

[`generate_methods_text()`](https://lunganlungpg.github.io/agribiostat/reference/generate_methods_text.md),
[`export_results_table()`](https://lunganlungpg.github.io/agribiostat/reference/export_results_table.md),
[`generate_appendix()`](https://lunganlungpg.github.io/agribiostat/reference/generate_appendix.md)

## Examples

``` r
if (FALSE) { # \dontrun{
mt  <- generate_methods_text(design_rcbd(c("A","B","C"), blocks = 3L))
compile_report(methods_text_obj = mt, output_file = "my_report",
               template = "html", title = "Rice Yield Trial")
} # }
```
