# Plot a Phylogenetic Tree

Produces a phylogenetic tree plot. Uses **ggtree** when available;
otherwise uses
[`ape::plot.phylo()`](https://rdrr.io/pkg/ape/man/plot.phylo.html) base
graphics.

## Usage

``` r
plot_phylo(
  tree,
  main = "Phylogenetic Tree",
  support_threshold = 70,
  tip_labels = TRUE,
  ...
)
```

## Arguments

- tree:

  A `phylo_tree_ml`, `phylo_tree_nj`, `bootstrap_result`, or
  [`ape::phylo`](https://rdrr.io/pkg/ape/man/read.tree.html) object.

- main:

  Character. Plot title. Default `"Phylogenetic Tree"`.

- support_threshold:

  Numeric. Bootstrap support threshold for highlighting clades (default
  70).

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
plot_phylo(tree)
#> ! The tree contained negative edge length. If you want to ignore the edge, you
#> can set `options(ignore.negative.edge=TRUE)`, then re-run ggtree.

```
