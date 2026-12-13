# Plot an Unrooted (Radial) Phylogenetic Tree

Displays a tree in unrooted/radial layout using `ape` or ggtree.

## Usage

``` r
plot_tree_unrooted(tree, main = "Unrooted Tree", tip_labels = TRUE, ...)
```

## Arguments

- tree:

  A `phylo_tree_ml`, `phylo_tree_nj`, `bootstrap_result`, or
  [`ape::phylo`](https://rdrr.io/pkg/ape/man/read.tree.html) object.

- main:

  Character. Plot title. Default `"Unrooted Tree"`.

- tip_labels:

  Logical. Show tip labels? Default `TRUE`.

- ...:

  Extra arguments forwarded to
  [`ape::plot.phylo()`](https://rdrr.io/pkg/ape/man/plot.phylo.html).

## Value

ggplot2 object (ggtree) or `NULL` invisibly (base graphics).

## Examples

``` r
fasta_lines <- c(
  ">Seq1", "ATGCATGCATGCATGCATGC",
  ">Seq2", "ATGCTTGCATGCATGCTTGC",
  ">Seq3", "ATGCATGCTTGCATGCATGC",
  ">Seq4", "ATGCATGCATGCTTGCATGC"
)
tmp <- tempfile(fileext = ".fasta")
writeLines(fasta_lines, tmp)
seqs <- read_fasta(tmp)
aln  <- align_sequences(seqs)
#> using Gonnet
tree <- build_tree_nj(aln)
plot_tree_unrooted(tree)
#> "daylight" method was used as default layout for unrooted tree.
#> Average angle change [1] 0.967072494170602
#> Average angle change [2] 0.217020421799174
#> Average angle change [3] 0.0609839285513155
#> Average angle change [4] 0.0523599665515299
#> Average angle change [5] 0.042883521639854

```
