# Construct a Neighbor-Joining Phylogenetic Tree

Builds an NJ tree from an aligned sequence object or distance matrix
using [`ape::nj()`](https://rdrr.io/pkg/ape/man/nj.html).

## Usage

``` r
build_tree_nj(alignment, dist_method = "JC69")
```

## Arguments

- alignment:

  An `aligned_sequences` object **or** a symmetric numeric distance
  matrix with row/column names.

- dist_method:

  Character. `"JC69"` (default) or `"JTT"`.

## Value

S3 object of class `phylo_tree_nj`:

- tree:

  [`ape::phylo`](https://rdrr.io/pkg/ape/man/read.tree.html) object.

- distance_matrix:

  Pairwise distance matrix.

- method:

  `"neighbor-joining"`.

- metadata:

  List: `dist_model`, `n_seqs`.

## References

Saitou & Nei (1987). The neighbor-joining method. *Mol. Biol. Evol.*,
4(4), 406-425.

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
print(tree)
#> NJ Phylogenetic Tree
#>   Method : neighbor-joining
#>   Tips   : 4
#>   Dist   : JC69
```
