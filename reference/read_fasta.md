# Read and Validate FASTA Sequences

Parses a FASTA-format file containing nucleotide or protein sequences.
Automatically detects sequence type, validates characters, and returns
an S3 object with per-sequence statistics.

## Usage

``` r
read_fasta(file, type = "auto", min_length = 10L)
```

## Arguments

- file:

  Character. Path to a FASTA file.

- type:

  Character. One of `"auto"` (default), `"nucleotide"`, or `"protein"`.

- min_length:

  Integer. Minimum acceptable sequence length (default 10).

## Value

S3 object of class `dna_sequences` or `protein_sequences`:

- sequences:

  Named character vector.

- type:

  `"nucleotide"` or `"protein"`.

- stats:

  Data frame: `name`, `length`, `gc_content`.

- metadata:

  List: `file`, `n_seqs`, `parse_date`.

## Details

**DNA alphabet**: A C G T plus IUPAC codes N R Y W S K M B D H V `-`.
**Protein alphabet**: standard 20 amino acids plus X Z B J U O `-`.

## References

IUPAC codes: <https://www.bioinformatics.org/sms/iupac.html>

## Examples

``` r
fasta_lines <- c(
  ">Seq1 Arabidopsis thaliana",
  "ATGCATGCATGCATGCATGC",
  ">Seq2 Oryza sativa",
  "ATGCTTGCATGCATGCTTGC"
)
tmp <- tempfile(fileext = ".fasta")
writeLines(fasta_lines, tmp)
seqs <- read_fasta(tmp)
print(seqs)
#> FASTA Sequences (file494840193ae1.fasta)
#>   2 sequence(s)  |  type: nucleotide
#>   Lengths: 20, 20 
```
