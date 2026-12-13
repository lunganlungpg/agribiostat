# Reroot a Phylogenetic Tree

Reroots a tree on a specified outgroup taxon or internal node.

## Usage

``` r
reroot_tree(tree, outgroup)
```

## Arguments

- tree:

  A `phylo_tree_ml`, `phylo_tree_nj`, `bootstrap_result`, or
  [`ape::phylo`](https://rdrr.io/pkg/ape/man/read.tree.html) object.

- outgroup:

  Character vector of one or more tip names, **or** an integer node
  number.

## Value

A rerooted [`ape::phylo`](https://rdrr.io/pkg/ape/man/read.tree.html)
object.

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
rerooted <- reroot_tree(tree, outgroup = "Seq4")
rerooted$tip.label
#> [1] "Seq1" "Seq2" "Seq3" "Seq4"
```
