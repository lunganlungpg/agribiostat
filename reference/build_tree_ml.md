# Construct a Maximum Likelihood Phylogenetic Tree

Builds an ML tree from aligned sequences using **phangorn**, starting
from a Neighbor-Joining tree and optimising likelihood.

## Usage

``` r
build_tree_ml(alignment, model = NULL, optimize = TRUE, ...)
```

## Arguments

- alignment:

  An `aligned_sequences` object.

- model:

  Character. Substitution model (default `"GTR"` for DNA, `"LG"` for
  protein).

- optimize:

  Logical. Run
  [`phangorn::optim.pml()`](https://klausvigo.github.io/phangorn/reference/pml.html)?
  Default `TRUE`.

- ...:

  Additional arguments to
  [`phangorn::pml()`](https://klausvigo.github.io/phangorn/reference/pml.html).

## Value

S3 object of class `phylo_tree_ml`:

- tree:

  [`ape::phylo`](https://rdrr.io/pkg/ape/man/read.tree.html) object.

- likelihood:

  Log-likelihood value.

- model:

  Substitution model.

- edge_lengths:

  Named numeric branch lengths.

- pml_fit:

  Full `pml` object from phangorn.

- metadata:

  List: `n_seqs`, `n_positions`, `alignment_method`.

## References

Schliep (2011). phangorn: phylogenetic analysis in R. *Bioinformatics*,
27(4), 592-593.

## Examples

``` r
fasta_lines <- c(
  ">Seq1", "ATGCATGCATGCATGCATGCATGCATGC",
  ">Seq2", "ATGCTTGCATGCATGCTTGCATGCTTGC",
  ">Seq3", "ATGCATGCTTGCATGCATGCTTGCATGC",
  ">Seq4", "ATGCATGCATGCTTGCATGCATGCATGC"
)
tmp <- tempfile(fileext = ".fasta")
writeLines(fasta_lines, tmp)
seqs <- read_fasta(tmp)
aln  <- align_sequences(seqs)
#> using Gonnet
tree <- build_tree_ml(aln)
#> Warning: I unrooted the tree
#> only one rate class, ignored optGamma
print(tree)
#> ML Phylogenetic Tree
#>   Model  : GTR
#>   Tips   : 4
#>   logLik : -52.6743
```
