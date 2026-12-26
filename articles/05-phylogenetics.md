# Module 5: Phylogenetics & Evolutionary Mapping

``` r

library(agristat)
```

## Overview

Module 5 of the **agristat** package provides a complete phylogenetic
analysis workflow:

1.  **[`read_fasta()`](https://lunganlungpg.github.io/agribiostat/reference/read_fasta.md)**
    — Import and validate DNA/protein sequences
2.  **[`align_sequences()`](https://lunganlungpg.github.io/agribiostat/reference/align_sequences.md)**
    — Multiple sequence alignment (ClustalOmega / MUSCLE)
3.  **[`build_tree_ml()`](https://lunganlungpg.github.io/agribiostat/reference/build_tree_ml.md)**
    — Maximum Likelihood tree construction (GTR, LG, …)
4.  **[`build_tree_nj()`](https://lunganlungpg.github.io/agribiostat/reference/build_tree_nj.md)**
    — Neighbor-Joining tree construction (JC69, p-distance)
5.  **[`bootstrap_tree()`](https://lunganlungpg.github.io/agribiostat/reference/bootstrap_tree.md)**
    — Bootstrap support values (0–100 %)
6.  **[`plot_phylo()`](https://lunganlungpg.github.io/agribiostat/reference/plot_phylo.md)**
    /
    **[`plot_tree_unrooted()`](https://lunganlungpg.github.io/agribiostat/reference/plot_tree_unrooted.md)**
    — Tree visualisation
7.  **[`write_tree()`](https://lunganlungpg.github.io/agribiostat/reference/write_tree.md)**
    — Export to Newick / Nexus
8.  **[`reroot_tree()`](https://lunganlungpg.github.io/agribiostat/reference/reroot_tree.md)**
    — Reroot on outgroup

------------------------------------------------------------------------

## Example DNA sequences

``` r

dna_lines <- c(
  ">AtCOI_Arabidopsis",  "ATGCATGCATGCATGCATGCATGCATGCATGCATGCATGC",
  ">OsCOI_Oryza",        "ATGCTTGCATGCATGCTTGCATGCTTGCATGCTTGCATGC",
  ">ZmCOI_Maize",        "ATGCATGCTTGCATGCATGCTTGCATGCATGCTTGCATGC",
  ">SbCOI_Sorghum",      "ATGCATGCATGCTTGCATGCATGCATGCATGCTTGCATGC",
  ">HvCOI_Barley",       "ATGCATGCATGCATGCTTGCATGCATGCATGCATGCTTGC"
)
tmp_fasta <- tempfile(fileext = ".fasta")
writeLines(dna_lines, tmp_fasta)
```

------------------------------------------------------------------------

## Step 1: Import and validate sequences

``` r

seqs <- read_fasta(tmp_fasta)
print(seqs)
#> FASTA Sequences (file2505113a72e0.fasta)
#>   5 sequence(s)  |  type: nucleotide
#>   Lengths: 40, 40, 40, 40, 40
summary(seqs)
#> FASTA Sequences Summary
#>   File   : /tmp/RtmpymtCYS/file2505113a72e0.fasta
#>   Type   : nucleotide
#>   Seqs   : 5
#>   Length : 40 - 40 (mean 40.0)
#>   GC%    : 50.0% - 50.0%
```

The returned object contains:

- `seqs$sequences` — named character vector of sequences
- `seqs$type` — `"nucleotide"` or `"protein"`
- `seqs$stats` — data frame with `name`, `length`, `gc_content`
- `seqs$metadata` — file, n_seqs, parse_date

``` r

seqs$stats
#>                                name length gc_content
#> AtCOI_Arabidopsis AtCOI_Arabidopsis     40        0.5
#> OsCOI_Oryza             OsCOI_Oryza     40        0.5
#> ZmCOI_Maize             ZmCOI_Maize     40        0.5
#> SbCOI_Sorghum         SbCOI_Sorghum     40        0.5
#> HvCOI_Barley           HvCOI_Barley     40        0.5
```

------------------------------------------------------------------------

## Step 2: Multiple sequence alignment

``` r

# Needs the package msa. Without it, sequences of different length are only
# filled up with gaps, with a warning, and must not be used for a tree.
aln <- align_sequences(seqs, method = "clustal")
#> using Gonnet
print(aln)
#> Aligned Sequences
#>   Method : clustal
#>   Seqs   : 5  |  Positions: 40
#>   Gaps   : 0.0%
```

``` r

# Inspect first few positions of the alignment matrix
aln$alignment_matrix[, 1:10]
#>                   [,1] [,2] [,3] [,4] [,5] [,6] [,7] [,8] [,9] [,10]
#> AtCOI_Arabidopsis "A"  "T"  "G"  "C"  "A"  "T"  "G"  "C"  "A"  "T"  
#> OsCOI_Oryza       "A"  "T"  "G"  "C"  "T"  "T"  "G"  "C"  "A"  "T"  
#> ZmCOI_Maize       "A"  "T"  "G"  "C"  "A"  "T"  "G"  "C"  "T"  "T"  
#> SbCOI_Sorghum     "A"  "T"  "G"  "C"  "A"  "T"  "G"  "C"  "A"  "T"  
#> HvCOI_Barley      "A"  "T"  "G"  "C"  "A"  "T"  "G"  "C"  "A"  "T"
```

------------------------------------------------------------------------

## Step 3a: Neighbor-Joining tree

``` r

nj_tree <- build_tree_nj(aln)
print(nj_tree)
#> NJ Phylogenetic Tree
#>   Method : neighbor-joining
#>   Tips   : 5
#>   Dist   : JC69
```

Inspect the pairwise distance matrix:

``` r

round(nj_tree$distance_matrix, 4)
#>                   AtCOI_Arabidopsis OsCOI_Oryza ZmCOI_Maize SbCOI_Sorghum
#> AtCOI_Arabidopsis            0.0000      0.1073      0.0790        0.0517
#> OsCOI_Oryza                  0.1073      0.0000      0.1367        0.1073
#> ZmCOI_Maize                  0.0790      0.1367      0.0000        0.0790
#> SbCOI_Sorghum                0.0517      0.1073      0.0790        0.0000
#> HvCOI_Barley                 0.0517      0.1073      0.1367        0.1073
#>                   HvCOI_Barley
#> AtCOI_Arabidopsis       0.0517
#> OsCOI_Oryza             0.1073
#> ZmCOI_Maize             0.1367
#> SbCOI_Sorghum           0.1073
#> HvCOI_Barley            0.0000
```

------------------------------------------------------------------------

## Step 3b: Maximum Likelihood tree

``` r

ml_tree <- build_tree_ml(aln, model = "GTR")
#> Warning: I unrooted the tree
#> only one rate class, ignored optGamma
print(ml_tree)
#> ML Phylogenetic Tree
#>   Model  : GTR
#>   Tips   : 5
#>   logLik : -83.1301
```

------------------------------------------------------------------------

## Step 4: Bootstrap support

``` r

bs <- bootstrap_tree(
  aln,
  tree_method    = "nj",
  num_replicates = 100,
  seed           = 42
)
print(bs)
#> Bootstrap Result
#>   Method : nj
#>   Reps   : 100
#>   Tips   : 5
#>   Support: 44.0% - 100.0% (mean 72.3%)
summary(bs)
#> Bootstrap Resampling Result
#>   Tree method   : nj
#>   Replicates    : 100
#>   Tips          : 5
#>   Support range : 44.0% - 100.0%
#>   Mean support  : 72.3%
#>   Nodes >= 70%  : 2 / 3
```

``` r

bs$support_values
#>   node support_pct
#> 1    6         100
#> 2    7          73
#> 3    8          44
```

Interpreting bootstrap values:

| Support % | Interpretation      |
|-----------|---------------------|
| ≥ 95      | Very strong support |
| 70 – 94   | Moderate support    |
| 50 – 69   | Weak support        |
| \< 50     | Not reliable        |

------------------------------------------------------------------------

## Step 5: Tree visualisation

``` r

# Rooted tree with bootstrap support labels
plot_phylo(bs, main = "NJ Bootstrap Tree", support_threshold = 70)
```

![](05-phylogenetics_files/figure-html/plot-tree-1.png)

``` r

# Unrooted (radial) display
plot_tree_unrooted(nj_tree, main = "Unrooted NJ Tree")
#> "daylight" method was used as default layout for unrooted tree.
#> Average angle change [1] 0.192935064527928
#> Average angle change [2] 0.0757151621135007
#> Average angle change [3] 0.0430009705586783
```

![](05-phylogenetics_files/figure-html/plot-unrooted-1.png)

------------------------------------------------------------------------

## Step 6: Rerooting the tree

``` r

rerooted <- reroot_tree(nj_tree, outgroup = "HvCOI_Barley")
class(rerooted)      # ape::phylo
#> [1] "phylo"
rerooted$tip.label
#> [1] "AtCOI_Arabidopsis" "OsCOI_Oryza"       "ZmCOI_Maize"      
#> [4] "SbCOI_Sorghum"     "HvCOI_Barley"
```

------------------------------------------------------------------------

## Step 7: Exporting trees

``` r

nwk_file <- tempfile(fileext = ".nwk")
write_tree(bs, file = nwk_file, format = "newick")
cat(readLines(nwk_file), sep = "\n")
#> (SbCOI_Sorghum:0.02533737637,ZmCOI_Maize:0.05368301037,((OsCOI_Oryza:0.06292631288,HvCOI_Barley:0.04439931985)44:0.01443019521,AtCOI_Arabidopsis:0.01144213159)73:0.01443019521)100;
```

``` r

nex_file <- tempfile(fileext = ".nex")
write_tree(bs, file = nex_file, format = "nexus")
# Show first 10 lines of the NEXUS file
cat(head(readLines(nex_file, warn = FALSE), 10), sep = "\n")
#> #NEXUS
#> [R-package APE, Sat Dec 26 15:11:58 2026]
#> 
#> BEGIN TAXA;
#>  DIMENSIONS NTAX = 5;
#>  TAXLABELS
#>      AtCOI_Arabidopsis
#>      OsCOI_Oryza
#>      ZmCOI_Maize
#>      SbCOI_Sorghum
```

------------------------------------------------------------------------

## Step 8: Utility functions

### Validate sequence characters

``` r

test_seqs <- c(
  Good    = "ATGCATGCATGCNRYW",
  BadChar = "ATGZ1234ATGC"
)
validate_sequence_format(test_seqs, type = "nucleotide")
#>      name valid illegal_chars
#> 1    Good  TRUE              
#> 2 BadChar FALSE     Z,1,2,3,4
```

### Extract bootstrap values

``` r

sv <- extract_bootstrap_values(bs)
hist(sv, main = "Bootstrap Support Distribution",
     xlab = "Support (%)", col = "steelblue", border = "white")
```

![](05-phylogenetics_files/figure-html/extract-bs-1.png)

### Compute distance matrix directly

``` r

dm <- compute_distance_matrix(aln$alignment_matrix,
                               seq_type = "nucleotide",
                               method   = "JC69")
round(dm, 4)
#>                   AtCOI_Arabidopsis OsCOI_Oryza ZmCOI_Maize SbCOI_Sorghum
#> AtCOI_Arabidopsis            0.0000      0.1073      0.0790        0.0517
#> OsCOI_Oryza                  0.1073      0.0000      0.1367        0.1073
#> ZmCOI_Maize                  0.0790      0.1367      0.0000        0.0790
#> SbCOI_Sorghum                0.0517      0.1073      0.0790        0.0000
#> HvCOI_Barley                 0.0517      0.1073      0.1367        0.1073
#>                   HvCOI_Barley
#> AtCOI_Arabidopsis       0.0517
#> OsCOI_Oryza             0.1073
#> ZmCOI_Maize             0.1367
#> SbCOI_Sorghum           0.1073
#> HvCOI_Barley            0.0000
```

------------------------------------------------------------------------

## Complete workflow example

``` r

# 1. Read sequences
seqs <- read_fasta("my_sequences.fasta")

# 2. Align
aln <- align_sequences(seqs, method = "clustal")

# 3. Build tree
nj  <- build_tree_nj(aln)
ml  <- build_tree_ml(aln, model = "GTR")

# 4. Bootstrap
bs <- bootstrap_tree(aln, tree_method = "nj", num_replicates = 1000,
                     seed = 42)

# 5. Visualise
plot_phylo(bs, support_threshold = 70)

# 6. Reroot
re <- reroot_tree(bs, outgroup = "outgroup_taxon")

# 7. Export
write_tree(re, "output_tree.nwk", format = "newick")
write_tree(re, "output_tree.nex", format = "nexus")
```

------------------------------------------------------------------------

## Package requirements

| Task                | Package      | Source                  |
|---------------------|--------------|-------------------------|
| Multiple alignment  | **msa**      | Bioconductor            |
| ML trees            | **phangorn** | CRAN                    |
| NJ trees, distances | **ape**      | CRAN                    |
| Tree visualisation  | **ggtree**   | Bioconductor (optional) |

Install Bioconductor packages with:

``` r

if (!requireNamespace("BiocManager", quietly = TRUE))
  install.packages("BiocManager")
BiocManager::install(c("msa", "ggtree"))
```

------------------------------------------------------------------------

## References

- Jukes & Cantor (1969). Evolution of protein molecules. *Mammalian
  Protein Metabolism*, 3, 21–132.
- Saitou & Nei (1987). The neighbor-joining method. *Mol. Biol. Evol.*,
  4(4), 406–425.
- Felsenstein (1981). Evolutionary trees from DNA sequences. *J. Mol.
  Evol.*, 17, 368–376.
- Felsenstein (1985). Confidence limits on phylogenies. *Evolution*,
  39(4), 783–791.
- Schliep (2011). phangorn: phylogenetic analysis in R.
  *Bioinformatics*, 27(4), 592–593.
