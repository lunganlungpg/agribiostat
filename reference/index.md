# Package index

## Package overview

Top-level package documentation.

- [`agristat`](https://lunganlungpg.github.io/agribiostat/reference/agristat-package.md)
  [`agristat-package`](https://lunganlungpg.github.io/agribiostat/reference/agristat-package.md)
  : agristat: Comprehensive Biostatistical Suite for Agricultural and
  Genetic Research

## Module 1 — Data Ingestion & Pre-Processing

Functions for importing field trial data, declaring hypotheses, and
testing statistical assumptions.

- [`declare_hypothesis()`](https://lunganlungpg.github.io/agribiostat/reference/declare_hypothesis.md)
  : Declare a Statistical Hypothesis
- [`check_assumptions()`](https://lunganlungpg.github.io/agribiostat/reference/check_assumptions.md)
  : Check Statistical Assumptions
- [`auto_transform()`](https://lunganlungpg.github.io/agribiostat/reference/auto_transform.md)
  : Auto-Transform Data for Normality
- [`suggest_nonparametric()`](https://lunganlungpg.github.io/agribiostat/reference/suggest_nonparametric.md)
  : Suggest Non-Parametric Alternatives
- [`chi_square_segregation()`](https://lunganlungpg.github.io/agribiostat/reference/chi_square_segregation.md)
  : Chi-Square Test for Mendelian Segregation
- [`import_field_data()`](https://lunganlungpg.github.io/agribiostat/reference/import_field_data.md)
  : Import Field Trial Data

## Module 2 — Field Layout Engine

Tools for constructing and visualising agricultural experimental
designs.

- [`design_crd()`](https://lunganlungpg.github.io/agribiostat/reference/design_crd.md)
  : Generate a Completely Randomised Design (CRD)
- [`design_rcbd()`](https://lunganlungpg.github.io/agribiostat/reference/design_rcbd.md)
  : Generate a Randomised Complete Block Design (RCBD)
- [`design_factorial()`](https://lunganlungpg.github.io/agribiostat/reference/design_factorial.md)
  : Generate a Factorial Experimental Design
- [`design_split_plot()`](https://lunganlungpg.github.io/agribiostat/reference/design_split_plot.md)
  : Generate a Split-Plot Design
- [`design_split_split_plot()`](https://lunganlungpg.github.io/agribiostat/reference/design_split_split_plot.md)
  : Generate a Split-Split-Plot Design
- [`design_strip_plot()`](https://lunganlungpg.github.io/agribiostat/reference/design_strip_plot.md)
  : Generate a Strip-Plot Design
- [`design_latin_square()`](https://lunganlungpg.github.io/agribiostat/reference/design_latin_square.md)
  : Generate a Latin Square Design
- [`design_alpha_lattice()`](https://lunganlungpg.github.io/agribiostat/reference/design_alpha_lattice.md)
  : Generate an Alpha-Lattice (Resolvable Incomplete Block) Design
- [`design_incomplete_block()`](https://lunganlungpg.github.io/agribiostat/reference/design_incomplete_block.md)
  : Generate an Incomplete Block Design, Balanced Where Possible (BIBD)
- [`design_augmented()`](https://lunganlungpg.github.io/agribiostat/reference/design_augmented.md)
  : Generate an Augmented Field Design
- [`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md)
  : Analyse an Experimental Design
- [`anova_table()`](https://lunganlungpg.github.io/agribiostat/reference/anova_table.md)
  : ANOVA Table with the Right Error Term for Each Factor
- [`compute_error_terms()`](https://lunganlungpg.github.io/agribiostat/reference/compute_error_terms.md)
  : Compute Error Term Degrees of Freedom for a Design
- [`get_error_structure()`](https://lunganlungpg.github.io/agribiostat/reference/get_error_structure.md)
  : Get the Error Structure of a Design
- [`extract_variance_components()`](https://lunganlungpg.github.io/agribiostat/reference/extract_variance_components.md)
  : Extract Variance Components from a Mixed Model
- [`plot_field_layout()`](https://lunganlungpg.github.io/agribiostat/reference/plot_field_layout.md)
  : Plot a Field Layout
- [`plot_anova_diagnostics()`](https://lunganlungpg.github.io/agribiostat/reference/plot_anova_diagnostics.md)
  : Plot ANOVA Diagnostic Plots

## Module 3 — Breeding & Genetics Analytics

AMMI analysis, GxE interaction, heritability estimation, QTL mapping,
and GWAS.

- [`analyze_gxe()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_gxe.md)
  : Analyse Genotype-by-Environment (GxE) Interaction
- [`fit_ammi()`](https://lunganlungpg.github.io/agribiostat/reference/fit_ammi.md)
  : Fit an AMMI (Additive Main Effects and Multiplicative Interaction)
  Model
- [`plot_ammi_biplot()`](https://lunganlungpg.github.io/agribiostat/reference/plot_ammi_biplot.md)
  : AMMI Biplot
- [`calc_heritability()`](https://lunganlungpg.github.io/agribiostat/reference/calc_heritability.md)
  : Compute Broad- and Narrow-Sense Heritability
- [`prepare_qtl_data()`](https://lunganlungpg.github.io/agribiostat/reference/prepare_qtl_data.md)
  : Prepare Data for QTL Mapping
- [`plot_qtl_map()`](https://lunganlungpg.github.io/agribiostat/reference/plot_qtl_map.md)
  : Plot QTL LOD Scan Results
- [`run_basic_gwas()`](https://lunganlungpg.github.io/agribiostat/reference/run_basic_gwas.md)
  : Run a Basic GWAS (Genome-Wide Association Study)
- [`plot_manhattan()`](https://lunganlungpg.github.io/agribiostat/reference/plot_manhattan.md)
  : Manhattan Plot for GWAS Results
- [`plot_qq_gwas()`](https://lunganlungpg.github.io/agribiostat/reference/plot_qq_gwas.md)
  : Q-Q Plot for GWAS P-values

## Module 4 — Mean Separation & Post-Hoc Tests

Multiple comparison procedures and mean separation letter formatting.

- [`mean_separation()`](https://lunganlungpg.github.io/agribiostat/reference/mean_separation.md)
  : Unified Mean Separation Dispatcher
- [`dmrt()`](https://lunganlungpg.github.io/agribiostat/reference/dmrt.md)
  : Duncan's Multiple Range Test
- [`tukey_hsd()`](https://lunganlungpg.github.io/agribiostat/reference/tukey_hsd.md)
  : Tukey's Honestly Significant Difference Test
- [`dunnett_test()`](https://lunganlungpg.github.io/agribiostat/reference/dunnett_test.md)
  : Dunnett's Test for Treatment vs Control Comparisons
- [`test_contrasts()`](https://lunganlungpg.github.io/agribiostat/reference/test_contrasts.md)
  : Orthogonal Contrast Testing
- [`plot_means()`](https://lunganlungpg.github.io/agribiostat/reference/plot_means.md)
  : Bar/Point Plot with Significance Letters
- [`plot_tukey()`](https://lunganlungpg.github.io/agribiostat/reference/plot_tukey.md)
  : Tukey HSD Interval Plot
- [`assign_letters()`](https://lunganlungpg.github.io/agribiostat/reference/assign_letters.md)
  : Assign Significance Letters to Ordered Means
- [`assign_letters_from_matrix()`](https://lunganlungpg.github.io/agribiostat/reference/assign_letters_from_matrix.md)
  : Assign Letters from a Significance Matrix
- [`validate_contrasts()`](https://lunganlungpg.github.io/agribiostat/reference/validate_contrasts.md)
  : Validate Orthogonality of a Contrast Matrix
- [`format_contrast_output()`](https://lunganlungpg.github.io/agribiostat/reference/format_contrast_output.md)
  : Format Contrast Output for Display

## Module 5 — Phylogenetics & Evolutionary Mapping

Phylogenetic tree construction, genetic distances, and trait mapping.

- [`read_fasta()`](https://lunganlungpg.github.io/agribiostat/reference/read_fasta.md)
  : Read and Validate FASTA Sequences
- [`validate_sequence_format()`](https://lunganlungpg.github.io/agribiostat/reference/validate_sequence_format.md)
  : Validate Sequence Format
- [`align_sequences()`](https://lunganlungpg.github.io/agribiostat/reference/align_sequences.md)
  : Align Multiple Sequences
- [`compute_distance_matrix()`](https://lunganlungpg.github.io/agribiostat/reference/compute_distance_matrix.md)
  : Compute a Pairwise Distance Matrix
- [`build_tree_nj()`](https://lunganlungpg.github.io/agribiostat/reference/build_tree_nj.md)
  : Construct a Neighbor-Joining Phylogenetic Tree
- [`build_tree_ml()`](https://lunganlungpg.github.io/agribiostat/reference/build_tree_ml.md)
  : Construct a Maximum Likelihood Phylogenetic Tree
- [`bootstrap_tree()`](https://lunganlungpg.github.io/agribiostat/reference/bootstrap_tree.md)
  : Bootstrap Support Values for a Phylogenetic Tree
- [`extract_bootstrap_values()`](https://lunganlungpg.github.io/agribiostat/reference/extract_bootstrap_values.md)
  : Extract Bootstrap Support Values
- [`plot_phylo()`](https://lunganlungpg.github.io/agribiostat/reference/plot_phylo.md)
  : Plot a Phylogenetic Tree
- [`plot_tree_unrooted()`](https://lunganlungpg.github.io/agribiostat/reference/plot_tree_unrooted.md)
  : Plot an Unrooted (Radial) Phylogenetic Tree
- [`reroot_tree()`](https://lunganlungpg.github.io/agribiostat/reference/reroot_tree.md)
  : Reroot a Phylogenetic Tree
- [`write_tree()`](https://lunganlungpg.github.io/agribiostat/reference/write_tree.md)
  : Export a Phylogenetic Tree to File

## Module 6 — Thesis Assembly & Export

Publication-ready tables, figures, and report generation utilities.

- [`generate_methods_text()`](https://lunganlungpg.github.io/agribiostat/reference/generate_methods_text.md)
  : Generate a Methods-Section Paragraph
- [`export_results_table()`](https://lunganlungpg.github.io/agribiostat/reference/export_results_table.md)
  : Export a Results Table in Various Formats
- [`export_figure()`](https://lunganlungpg.github.io/agribiostat/reference/export_figure.md)
  : Export a Plot to a File
- [`generate_appendix()`](https://lunganlungpg.github.io/agribiostat/reference/generate_appendix.md)
  : Generate an Appendix Section
- [`compile_report()`](https://lunganlungpg.github.io/agribiostat/reference/compile_report.md)
  : Compile a Complete Statistical Analysis Report
- [`thesis_template_methods()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_methods.md)
  : Methods-Section Thesis Template
- [`thesis_template_results()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_results.md)
  : Results-Section Thesis Template
- [`thesis_template_discussion()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_discussion.md)
  : Discussion-Section Thesis Template
- [`fill_template()`](https://lunganlungpg.github.io/agribiostat/reference/fill_template.md)
  : Fill Placeholders in a Thesis Template

## Print and summary methods

- [`print(`*`<agristat_aov>`*`)`](https://lunganlungpg.github.io/agribiostat/reference/print.agristat_aov.md)
  : Print an agristat_aov Object

- [`print(`*`<assumption_report>`*`)`](https://lunganlungpg.github.io/agribiostat/reference/print.assumption_report.md)
  :

  Print an `assumption_report` Object

- [`print(`*`<auto_transform_result>`*`)`](https://lunganlungpg.github.io/agribiostat/reference/print.auto_transform_result.md)
  :

  Print an `auto_transform_result` Object

- [`print(`*`<chi_square_result>`*`)`](https://lunganlungpg.github.io/agribiostat/reference/print.chi_square_result.md)
  :

  Print a `chi_square_result` Object

- [`print(`*`<field_design>`*`)`](https://lunganlungpg.github.io/agribiostat/reference/print.field_design.md)
  : Print a field_design Object

- [`print(`*`<hypothesis>`*`)`](https://lunganlungpg.github.io/agribiostat/reference/print.hypothesis.md)
  :

  Print a `hypothesis` Object

- [`summary(`*`<agristat_aov>`*`)`](https://lunganlungpg.github.io/agribiostat/reference/summary.agristat_aov.md)
  : Summarise an agristat_aov Object

- [`summary(`*`<assumption_report>`*`)`](https://lunganlungpg.github.io/agribiostat/reference/summary.assumption_report.md)
  :

  Summarise an `assumption_report` Object

- [`summary(`*`<auto_transform_result>`*`)`](https://lunganlungpg.github.io/agribiostat/reference/summary.auto_transform_result.md)
  :

  Summarise an `auto_transform_result` Object

- [`summary(`*`<field_design>`*`)`](https://lunganlungpg.github.io/agribiostat/reference/summary.field_design.md)
  : Summarise a field_design Object

- [`summary(`*`<hypothesis>`*`)`](https://lunganlungpg.github.io/agribiostat/reference/summary.hypothesis.md)
  :

  Summarise a `hypothesis` Object

## Classes and topic overviews

- [`new_field_design()`](https://lunganlungpg.github.io/agribiostat/reference/new_field_design.md)
  : Internal Constructor for field_design Objects
- [`phylogenetics`](https://lunganlungpg.github.io/agribiostat/reference/phylogenetics.md)
  : Module 5: Phylogenetics & Evolutionary Mapping
