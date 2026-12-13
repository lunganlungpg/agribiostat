# Validate Sequence Format

Checks sequences for illegal IUPAC characters and returns a summary.

## Usage

``` r
validate_sequence_format(sequences, type = "nucleotide")
```

## Arguments

- sequences:

  Named character vector of sequences (upper-cased internally).

- type:

  Character. `"nucleotide"` (default) or `"protein"`.

## Value

Data frame: `name`, `valid` (logical), `illegal_chars`.

## Examples

``` r
validate_sequence_format(
  c(Seq1 = "ATGCATGC", Seq2 = "ATGZATGC"),
  type = "nucleotide"
)
#>   name valid illegal_chars
#> 1 Seq1  TRUE              
#> 2 Seq2 FALSE             Z
```
