# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## Unreleased

### Fixed

- **`plot_qq_gwas()` drew the points in the wrong order:** the smallest p-value
  stood at the largest expected one. Data without any effect gave a falling
  curve instead of the diagonal, and real hits appeared at the left edge. The
  inflation factor lambda was right.
- `run_basic_gwas()` skipped markers coded -1, 0, 1 without a word (all p-values
  `NA`). It now says which coding it needs.
- Chromosomes given as text were sorted 1, 10, 2 in tables and plots.
- `prepare_qtl_data()` gave the wrong markers to repeated measurements of one
  individual, and read unknown marker codes as missing without a warning.

- **`align_sequences()` did not align anything when the package msa was
  missing**, said nothing, and called the result "clustal". Sequences without
  their first two bases then looked unrelated. It now warns and says "none".
- **Unknown bases (N, R, Y, ...) counted as differences** in the distances of
  `build_tree_nj()`. Six N in 30 bases gave two equal sequences a distance of
  0.23. They are left out now, as in `ape::dist.dna()`.
- **`read_fasta()` took RNA for protein**, and gave a header without a sequence
  at the end of the file the sequence "NA".
- `bootstrap_tree()` gave `NA` instead of 0 for groups that no replicate shows.

- **`design_augmented()` planted the checks in the first plots of every block**
  instead of at random places among the test lines. A fertility trend within
  the blocks then went into every comparison of a line with a check. It also
  left blocks uneven (10 lines in 4 blocks gave 3, 3, 3 and 1).

- **`check_assumptions()` tested the yields for normality instead of the
  errors.** With clear treatment differences, sound data failed the
  Shapiro-Wilk test and a rank test was recommended. With `groups` it now tests
  the deviations from the group means. A fitted model can be given as well, for
  trials with blocks.
- **`auto_transform()` always proposed a transformation**, also for data that
  need none, and wrote it on the wrong side of the formula
  (`yield ~ log(x)` instead of `log(yield) ~ treatment`). It has a new argument
  `groups`, for the same reason as above.
- `import_field_data()` read tab-separated files, and files with semicolons and
  decimal commas, into a single column.
- `chi_square_segregation()` called the shares 0.75 and 0.25 a "1:0 ratio".

- **Significance letters were wrong when groups overlap.** Four means of which
  each differs only from the next but one got "a, a, b, b" instead of
  "a, ab, bc, c", which declared the second and third different. This affected
  `dmrt()`, `tukey_hsd()` and `mean_separation()`. Two means now share a letter
  if, and only if, they are not significantly different.
- **`tukey_hsd()` on a vector of means gave p-values that were too small** and
  intervals that were too narrow by a factor of 1.41. It now equals
  `stats::TukeyHSD()`. Calls with an `aov` model were right.
- **Tukey letters ignored treatments with a hyphen in their name**, such as
  "IR-64": all of them got the letter "a", however different they were.

- **Strip plots were analysed with one error term.** `analyze_design()` tested
  the row and the column factor against the error of single plots. With real
  differences between strips, a factor without any effect came out significant in
  about 20 % of trials instead of 5 %. Each factor now has its own error.
- **Split-split plots had no error term for the sub-plots**, and split and
  split-split plots left out the blocks. Both are now in the model.
- **Error degrees of freedom of split, split-split and strip plots** were those
  of a trial without blocks taken out, for example 5 instead of 4 for five
  blocks and two whole-plot levels (`compute_error_terms()`,
  `get_error_structure()`). They now match the ANOVA table.

- **`design_incomplete_block()` did not make balanced designs.** It dealt the
  genotypes out at random, called the result "BIBD", and could plant a genotype
  twice in one block. It now builds a balanced design where the numbers allow
  it, and says so where they do not (`design_type` is then `"IBD"`).
- `design_alpha_lattice()` also dealt at random; two genotypes could meet
  in every replicate. It now uses a generating array (Patterson and Williams
  1976) and reports how often pairs meet.
- **The confidence interval of `calc_heritability()` depended on the unit of
  the yield**: 0 to 1 in t/ha and 0.373 to 0.377 in kg/ha for the same trial.
  It is now the exact interval and needs `n_genotypes` and `n_rep`.
- `analyze_gxe()` left the interaction out of its ANOVA table, and years or
  numbered genotypes were read as measurements or stopped the function.
- `prepare_qtl_data()` reported the share of the rarest genotype as the minor
  allele frequency.

- `mean_separation()` and `test_contrasts()` always compared the first factor of
  the model. For `yield ~ block + treatment` that was the block. The new
  argument `which` chooses the factor, and a message names it otherwise.
- `mean_separation(method = "dunnett")` left the blocks out of the error. It now
  uses the error of the fitted model.
- `dunnett_test()` failed with missing values and with unused factor levels.
- `test_contrasts()` ignored column names; columns in another order were read
  as other treatments.
- `export_results_table()` printed the raw object for Tukey, Dunnett and
  `mean_separation()` results. It now gives their table.
- The examples in the README run again; four of six used old argument names.

### Added

- `tukey_hsd()` compares combinations of factors, for example
  `which = "nitrogen:variety"`. `plot_means()` accepts results of `dmrt()`.
- `calc_heritability()` returns the heritability of genotype means, `H2_mean`.
- `anova_table()`: the classical ANOVA table with one error line for each plot
  size, with p-values, also for split, split-split and strip plots.
  `export_results_table()` uses it, so these designs can now be exported.

Please run these analyses again if you used the letters, the means vector, or
strip and split-split plots.

## agristat 1.0.1

### Fixed

- `align_sequences()` labelled msa's rows by input position, but msa reorders
  sequences, so names could land on the wrong sequence. It now keeps input
  order and takes labels from msa's output; if msa itself errors, it warns
  and falls back instead of stopping.
- `reroot_tree()` gives a clear message when outgroup tips do not form a clade.
- `reroot_tree()` with several outgroup tips failed on ape >= 5.8 ("ambiguous
  resolution of the root node"); tip labels are now passed to ape directly.
- `build_tree_ml()` no longer crashes when phangorn's NNI search rejects the
  tree (e.g. after it drops duplicate sequences); it warns and keeps the NJ
  topology.
- The internal helpers `.is_whole_number()`, `.validate_data_frame()`,
  `.check_column_exists()`, `format_p_value()` and `format_statistic()` were
  called everywhere but never defined, so most design and genetics functions
  stopped with "could not find function". They now exist (160 test failures
  down to 0).
- `dmrt()` critical ranges now use the studentized range,
  \eqn{R_p = q_{(1-\alpha)^{p-1}}(p, df) \cdot SE}. They previously used a
  t quantile at a growing alpha, so ranges *shrank* with p and DMRT was more
  liberal than an unprotected LSD.
- `dunnett_test()` now gives true Dunnett (multivariate t) p-values via
  `mvtnorm`; both code paths previously computed Bonferroni.
- `get_error_structure()` and `extract_variance_components()`, announced in
  1.0.0 and used in the field-designs vignette, are now actually exported.
- `tukey_hsd()` results gain `print()` and `summary()` methods.
- `read_fasta()` no longer labels DNA containing the IUPAC code `D` as protein.
- Saturated JC69 distances (unrelated sequences) no longer crash tree building;
  they are capped with a warning. `reroot_tree()` works with a single tip, and
  ML trees start from a strictly binary NJ tree.
- R CMD check: removed five unused Imports (`agricolae`, `dplyr`, `nlme`,
  `survival`, `tidyr`), declared `writexl`, escaped non-ASCII code, fixed
  broken Rd links and repository URLs (`lunganlungpg/agribiostat`), and dropped
  the empty `data/` directory.

## agristat 1.0.0

### Added

#### Module 6 — Thesis Assembly & Export (Phase 7, Steps 50–57)

- `generate_methods_text()` — auto-generates a publication-quality methods
  paragraph from design, analysis, and post-hoc objects; returns S3 class
  `methods_text` with `$text`, `$sections`, and `$references`
- `export_results_table()` — renders ANOVA, means, or GWAS results as
  Markdown, HTML, LaTeX, or CSV; supports writing directly to a file
- `export_figure()` — saves ggplot2 or base-R graphics to PNG, PDF, SVG, or
  EPS at configurable DPI (default 300); returns file path, size, and format
- `generate_appendix()` — produces a structured appendix with descriptive
  statistics, Shapiro-Wilk residual normality test, and raw data table;
  returns S3 class `appendix`
- `compile_report()` — assembles methods text, results tables, figures, and
  appendix into an Rmd document; renders via `rmarkdown::render()` when
  available, otherwise writes a plain Markdown file
- `thesis_template_methods()`, `thesis_template_results()`,
  `thesis_template_discussion()` — opinionated academic section templates
  with `{placeholder}` tokens; return S3 class `thesis_template`
- `fill_template()` — substitutes `{placeholder}` tokens with supplied values
- `print.methods_text()`, `print.appendix()`, `print.thesis_template()` —
  S3 display methods
- Test suite in `tests/testthat/test-thesis-export.R` (45 tests)
- Vignette `vignettes/06-thesis-export.Rmd` with end-to-end rice yield trial

#### Module 5 — Phylogenetics & Evolutionary Mapping (Phase 6, Steps 34–49)

- `read_fasta()` — parses FASTA files; auto-detects nucleotide / protein
  type; returns S3 class `dna_sequences` or `protein_sequences`
- `validate_sequence_format()` — validates character alphabet and length
- `align_sequences()` — performs multiple sequence alignment; returns S3
  class `aligned_sequences`
- `compute_distance_matrix()` — computes pairwise evolutionary distances
- `build_tree_nj()` — Neighbour-Joining tree construction; returns S3 class
  `phylo_tree_nj`
- `build_tree_ml()` — Maximum-Likelihood tree construction; returns S3 class
  `phylo_tree_ml`
- `bootstrap_tree()` — bootstrap resampling for branch support values
- `extract_bootstrap_values()` — extracts bootstrap support from a `phylo`
  object
- `plot_phylo()` — plots a rooted phylogenetic tree with bootstrap labels
- `plot_tree_unrooted()` — unrooted (circular) tree plot
- `reroot_tree()` — midpoint or outgroup re-rooting
- `write_tree()` — exports tree in Newick or Nexus format
- Test suite in `tests/testthat/test-phylogenetics.R`
- Vignette `vignettes/05-phylogenetics.Rmd`

#### Module 4 — Mean Separation & Post-Hoc Tests (Phase 5, Steps 26–33)

- `dmrt()` — Duncan's Multiple Range Test; returns S3 class `dmrt_result`
  with means table and critical ranges; supports unequal replication via
  harmonic-mean correction
- `tukey_hsd()` — Tukey's Honestly Significant Difference; returns S3 class
  `tukey_result` with pairwise differences and confidence intervals
- `dunnett_test()` — Dunnett's many-to-one comparison with a control;
  returns S3 class `dunnett_result`
- `test_contrasts()` — user-defined linear contrasts; returns S3 class
  `contrast_result`
- `mean_separation()` — dispatcher that routes to DMRT, Tukey, or Dunnett
  based on the `method` argument
- `plot_means()` — bar or point plot of treatment means with error bars and
  significance letters
- `plot_tukey()` — compact letter display plot for Tukey results
- Helpers: `assign_letters()`, `assign_letters_from_matrix()`,
  `validate_contrasts()`, `format_contrast_output()` (exported)
- Test suite in `tests/testthat/test-posthoc.R`
- Vignette `vignettes/04-mean-separation.Rmd`

#### Module 3 — Breeding & Genetics Analytics (Phase 4, Steps 18–25)

- `design_alpha_lattice()` — generates alpha-lattice incomplete block designs
- `design_incomplete_block()` — balanced incomplete block design generator
- `design_augmented()` — augmented design with checks and unreplicated entries
- `analyze_gxe()` — genotype-by-environment interaction analysis; returns S3
  class `gxe_result` with stability statistics (Eberhart-Russell)
- `fit_ammi()` — AMMI (Additive Main Effects and Multiplicative Interaction)
  model; returns S3 class `ammi_result` with IPCAs and variance partitioning
- `plot_ammi_biplot()` — biplot of genotype and environment scores
- `calc_heritability()` — broad-sense heritability via ANOVA components;
  returns S3 class `heritability_result`
- `prepare_qtl_data()` — data preparation for QTL mapping
- `plot_qtl_map()` — visualises QTL positions on a linkage map
- `run_basic_gwas()` — simple marker-trait association scan; returns S3 class
  `gwas_result`
- `plot_manhattan()` — Manhattan plot with genome-wide significance threshold
- `plot_qq_gwas()` — QQ plot for GWAS p-values
- Test suite in `tests/testthat/test-genetics.R`
- Vignette `vignettes/03-genetics-gwas.Rmd`

#### Module 2 — Field Layout Engine (Phase 3, Steps 8–17)

- `design_crd()` — Completely Randomised Design layout with randomisation
- `design_rcbd()` — Randomised Complete Block Design
- `design_factorial()` — two-way or multi-way factorial design
- `design_split_plot()` — split-plot design with whole-plot and sub-plot factors
- `design_split_split_plot()` — three-level split-split-plot design
- `design_strip_plot()` — strip-plot (criss-cross) design
- `design_latin_square()` — Latin Square design
- All design functions return S3 class `field_design` via `new_field_design()`
- `analyze_design()` — fits the appropriate ANOVA model for a `field_design`;
  returns S3 class `agristat_aov` with `$model`, `$design`, `$response`
- `plot_field_layout()` — ggplot2 tile map of the randomised field layout
- `compute_error_terms()` — extracts degrees of freedom for each error stratum
- `get_error_structure()` — returns the error structure for a design type
- `extract_variance_components()` — variance component estimation
- Test suite in `tests/testthat/test-field-layouts.R`
- Vignette `vignettes/02-field-designs.Rmd`

#### Module 1 — Data Ingestion & Pre-Processing (Phase 2, Steps 1–7)

- `declare_hypothesis()` — S3 class `hypothesis` for tracking null and
  alternative hypotheses with significance level and declaration timestamp
- `print.hypothesis()`, `summary.hypothesis()` — S3 display methods
- `check_assumptions()` — Shapiro-Wilk normality and Levene's homogeneity of
  variance tests; returns S3 class `assumption_report` with pass/fail flags
- `auto_transform()` — evaluates log, sqrt, inverse, and Box-Cox
  transformations; selects best by Shapiro-Wilk p-value
- `suggest_nonparametric()` — recommends Mann-Whitney U, Kruskal-Wallis,
  Welch's t-test, or Welch ANOVA based on assumption failures
- `chi_square_segregation()` — Mendelian segregation chi-square test for any
  ratio (3:1, 9:3:3:1, 15:1, etc.)
- `import_field_data()` — reads CSV, TSV, Excel, GeoJSON, and Shapefile with
  automatic type detection and missing-value standardisation
- `format_p_value()`, `format_statistic()`, `format_effect_size()` —
  publication-ready formatting helpers
- Test suite in `tests/testthat/test-data-ingestion.R`
- Vignette `vignettes/01-data-ingestion.Rmd`

#### Package Infrastructure (Phase 1)

- Complete `DESCRIPTION` with GPL-3 licence and all module dependencies
- NAMESPACE configured for roxygen2 auto-generation
- Package-level documentation in `R/agristat-package.R`
- Testing infrastructure using testthat 3rd edition
- 4 GitHub Actions workflows (R-CMD-check, coverage, pkgdown, lint)
- `_pkgdown.yml` with Bootstrap 5 pkgdown site
- `README.md`, `NEWS.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`
