# Export a Phylogenetic Tree to File

Writes a tree to Newick or Nexus format (compatible with FigTree, iTOL,
Mesquite).

## Usage

``` r
write_tree(tree, file, format = "newick", append = FALSE)
```

## Arguments

- tree:

  A `phylo_tree_ml`, `phylo_tree_nj`, `bootstrap_result`, or
  [`ape::phylo`](https://rdrr.io/pkg/ape/man/read.tree.html) object.

- file:

  Character. Output file path.

- format:

  Character. `"newick"` (default) or `"nexus"`.

- append:

  Logical. Append to existing file? Default `FALSE`.

## Value

The tree string (invisibly).

## Examples

``` r
fasta_lines <- c(
  ">Seq1", "ATGCATGCATGCATGCATGC",
  ">Seq2", "ATGCTTGCATGCATGCTTGC",
  ">Seq3", "ATGCATGCTTGCATGCATGC",
  ">Seq4", "ATGCATGCATGCTTGCATGC"
)
tmp_fasta <- tempfile(fileext = ".fasta")
writeLines(fasta_lines, tmp_fasta)
seqs <- read_fasta(tmp_fasta)
aln  <- align_sequences(seqs)
#> using Gonnet
tree <- build_tree_nj(aln)
tmp_nwk <- tempfile(fileext = ".nwk")
write_tree(tree, file = tmp_nwk, format = "newick")
cat(readLines(tmp_nwk), sep = "\n")
#> (Seq4:0.05366281637,Seq2:0.05366281637,(Seq1:0.1114693213,Seq3:-0.00414368857):0.00222552582);
```
