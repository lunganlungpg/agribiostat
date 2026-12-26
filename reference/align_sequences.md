# Align Multiple Sequences

Performs multiple sequence alignment using ClustalOmega or MUSCLE via
the **msa** package when available. Without it nothing is aligned:
sequences of one length are used as they are, shorter ones get gaps at
the end, with a warning.

## Usage

``` r
align_sequences(sequences, method = "clustal", ...)
```

## Arguments

- sequences:

  A `dna_sequences` or `protein_sequences` object.

- method:

  Character. `"clustal"` (default) or `"muscle"`.

- ...:

  Extra arguments forwarded to
  [`msa::msa()`](https://rdrr.io/pkg/msa/man/msa.html).

## Value

S3 object of class `aligned_sequences`:

- alignment:

  Raw alignment from
  [`msa::msa()`](https://rdrr.io/pkg/msa/man/msa.html) or character
  matrix.

- alignment_matrix:

  Character matrix (sequences x positions).

- method:

  Alignment method; begins with `"none"` if nothing was aligned.

- stats:

  Data frame: `n_seqs`, `n_pos`, `gap_pct`, `coverage`.

- type:

  Sequence type.

## References

Sievers & Higgins (2018). Clustal Omega for making accurate alignments
of many protein sequences. *Protein Science*, 27(1), 135-145.

## Examples

``` r
fasta_lines <- c(
  ">Seq1", "ATGCATGCATGCATGCATGC",
  ">Seq2", "ATGCTTGCATGCATGCTTGC",
  ">Seq3", "ATGCATGCTTGCATGCATGC"
)
tmp <- tempfile(fileext = ".fasta")
writeLines(fasta_lines, tmp)
seqs <- read_fasta(tmp)
aln  <- align_sequences(seqs)
#> using Gonnet
dim(aln$alignment_matrix)
#> [1]  3 20
```
