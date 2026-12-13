# Export a Plot to a File

Saves a ggplot2 object (or the current base-graphics device) to a file
in one of several publication-quality formats.

## Usage

``` r
export_figure(
  plot_obj = NULL,
  file,
  format = "png",
  width = 7,
  height = 5,
  dpi = 300,
  title = NULL,
  experiment_id = NULL
)
```

## Arguments

- plot_obj:

  A `ggplot` object, or `NULL` to capture the current base-graphics
  device.

- file:

  Character. Output file path (including extension or just stem — the
  correct extension is appended automatically if missing).

- format:

  Character. One of `"png"` (default), `"pdf"`, `"svg"`, or `"eps"`.

- width:

  Numeric. Figure width in inches (default `7`).

- height:

  Numeric. Figure height in inches (default `5`).

- dpi:

  Integer. Dots per inch for raster formats (default `300`).

- title:

  Character or `NULL`. Optional title prepended via
  [`ggplot2::ggtitle()`](https://ggplot2.tidyverse.org/reference/labs.html)
  before saving (ggplot2 objects only).

- experiment_id:

  Character or `NULL`. Optional identifier appended to the figure
  metadata comment.

## Value

Invisibly, a named list with elements:

- `file_path`:

  Absolute path to the saved file.

- `size_kb`:

  File size in kilobytes.

- `resolution`:

  DPI value used.

- `format`:

  Format string used.

## See also

[`compile_report()`](https://lunganlungpg.github.io/agribiostat/reference/compile_report.md),
[`generate_appendix()`](https://lunganlungpg.github.io/agribiostat/reference/generate_appendix.md)

## Examples

``` r
if (FALSE) { # \dontrun{
library(ggplot2)
p <- ggplot(mtcars, aes(wt, mpg)) + geom_point()
info <- export_figure(p, file = "scatter.png", format = "png", dpi = 150)
info$size_kb
} # }
```
