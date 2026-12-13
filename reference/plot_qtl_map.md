# Plot QTL LOD Scan Results

Visualises the output of a QTL scan (e.g., `qtl::scanone()`) as a
ggplot2 plot, showing LOD scores along the genome with a horizontal
significance threshold line.

## Usage

``` r
plot_qtl_map(scan_result, threshold = 3, trait_name = "QTL Scan")
```

## Arguments

- scan_result:

  A data frame with columns `chr` (chromosome), `pos` (cM position), and
  `lod` (LOD score). Compatible with the output of `qtl::scanone()`.

- threshold:

  Numeric. Genome-wide significance threshold for LOD scores (default
  `3.0`).

- trait_name:

  Character. Title label for the plot (default `"QTL Scan"`).

## Value

A `ggplot` object.

## See also

[`prepare_qtl_data()`](https://lunganlungpg.github.io/agribiostat/reference/prepare_qtl_data.md)

## Examples

``` r
set.seed(5)
scan <- data.frame(
  chr = rep(1:3, each = 20L),
  pos = rep(seq(0, 95, 5), 3L),
  lod = c(rexp(20, 1), rexp(20, 0.5), rexp(20, 1))
)
p <- plot_qtl_map(scan, threshold = 2.5)
# print(p)
```
