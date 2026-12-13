# Bootstrap Support Values for a Phylogenetic Tree

Resamples alignment columns with replacement, reconstructs a tree for
each bootstrap replicate, and computes clade support values (0-100 %).

## Usage

``` r
bootstrap_tree(
  alignment,
  tree_method = "nj",
  num_replicates = 100L,
  seed = 42L,
  keep_replicates = FALSE,
  tree_args = list()
)
```

## Arguments

- alignment:

  An `aligned_sequences` object.

- tree_method:

  Character. `"nj"` (default) or `"ml"`.

- num_replicates:

  Integer. Bootstrap replicates (default 100).

- seed:

  Integer. Random seed for reproducibility (default 42).

- keep_replicates:

  Logical. Store replicate trees? Default `FALSE`.

- tree_args:

  Named list of extra arguments to the tree builder.

## Value

S3 object of class `bootstrap_result`:

- consensus_tree:

  [`ape::phylo`](https://rdrr.io/pkg/ape/man/read.tree.html) with
  bootstrap support in `node.label`.

- support_values:

  Data frame: `node`, `support_pct`.

- num_replicates:

  Integer.

- tree_method:

  Character.

- replicate_trees:

  List or `NULL`.

## Details

Values \>= 70 % indicate moderate support; \>= 95 % strong support. Uses
[`ape::prop.clades()`](https://rdrr.io/pkg/ape/man/boot.phylo.html) to
map support counts onto the original topology.

## References

Felsenstein (1985). Confidence limits on phylogenies: an approach using
the bootstrap. *Evolution*, 39(4), 783-791.

## Examples

``` r
fasta_lines <- c(
  ">Seq1", "ATGCATGCATGCATGCATGCATGCATGCATGCATGCATGC",
  ">Seq2", "ATGCTTGCATGCATGCTTGCATGCTTGCATGCTTGCATGC",
  ">Seq3", "ATGCATGCTTGCATGCATGCTTGCATGCATGCTTGCATGC",
  ">Seq4", "ATGCATGCATGCTTGCATGCATGCATGCATGCTTGCATGC"
)
tmp <- tempfile(fileext = ".fasta")
writeLines(fasta_lines, tmp)
seqs <- read_fasta(tmp)
aln  <- align_sequences(seqs)
#> using Gonnet
bs   <- bootstrap_tree(aln, num_replicates = 10, seed = 1)
print(bs)
#> Bootstrap Result
#>   Method : nj
#>   Reps   : 10
#>   Tips   : 4
#>   Support: 80.0% - 100.0% (mean 90.0%)
```
