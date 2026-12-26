# agristat

> **Comprehensive Biostatistical Suite for Agricultural and Genetic
> Research**  
> An integrated R package providing end-to-end workflows from field
> experimental layout and phenotypic data ingestion, to advanced
> breeding analytics, phylogenetics, and automated thesis/publication
> reporting.

------------------------------------------------------------------------

## 🌟 Key Highlights

- **Field Layout Engine**: Generate, randomize, and visualize standard
  and complex agricultural designs (CRD, RCBD, Latin Square, Factorial,
  Split-Plot, Split-Split Plot, Strip Plot, Augmented Block, Alpha
  Lattice).
- **Automated Assumption Diagnostics**: Automated Shapiro-Wilk
  normality, Levene/Bartlett homoscedasticity, outlier detection, and
  smart Box-Cox power transformations.
- **Breeding & Multi-Environment Analytics**: G×E interaction
  partitioning, AMMI (Additive Main Effects and Multiplicative
  Interaction) biplot generation, broad-sense heritability ($`H^2`$),
  and single-marker GWAS with publication-quality Manhattan and Q-Q
  plots.
- **Comprehensive Post-Hoc Tests**: Duncan’s Multiple Range Test (DMRT),
  Tukey’s HSD, Dunnett’s test against controls, and orthogonal
  polynomial contrasts with automatic compact letter display (CLD).
- **Phylogenetics & Evolutionary Mapping**: FASTA sequence parsing,
  pairwise distance matrices, Neighbor-Joining (NJ), Maximum
  Likelihood (ML) tree construction with bootstrap support and unrooted
  tree plotting.
- **Thesis & Publication Assembly**: Auto-generated Materials & Methods
  text in scientific prose, APA-formatted ANOVA tables, 300 DPI
  publication figures, and complete thesis chapter templates.

------------------------------------------------------------------------

## 🗺️ System Architecture

``` mermaid
flowchart TD
    subgraph M1["Module 1: Ingestion & Pre-processing"]
        A["Raw Field Data (.csv, .xlsx)"] --> B["Hypothesis Tracking & Data Checks"]
        B --> C["Normality / Homoscedasticity Tests"]
        C --> D["Auto-Transformation (Box-Cox, Log)"]
    end

    subgraph M2["Module 2: Field Layout Engine"]
        E["Design Selection (CRD, RCBD, Split-Plot, Alpha-Lattice)"]
        E --> F["Field Plot Layout & Randomization Map"]
        F --> G["Multi-Strata ANOVA & Diagnostics"]
    end

    subgraph M3["Module 3: Breeding & Genetics"]
        H["Genotypic & Phenotypic Data"] --> I["G×E Interaction & AMMI Biplot"]
        H --> J["Broad-Sense Heritability (H²)"]
        H --> K["GWAS & Manhattan Plot"]
    end

    subgraph M4["Module 4: Mean Separation"]
        L["Treatment Means & MSE"] --> M["DMRT / Tukey HSD / Dunnett"]
        M --> N["Compact Letter Display (CLD) & Barplots"]
    end

    subgraph M5["Module 5: Phylogenetics"]
        O["FASTA Sequences"] --> P["Alignment & Distance Matrix"]
        P --> Q["Neighbor-Joining / ML Trees + Bootstrap"]
    end

    subgraph M6["Module 6: Thesis Assembly"]
        D & G & I & N & Q --> R["Automated Methods Section Generator"]
        R --> S["Formatted APA / LaTeX / Word Tables"]
        R --> T["Publication Figures (300 DPI) & Thesis Template"]
    end
```

------------------------------------------------------------------------

## 📦 Six Integrated Modules

| \# | Module | Key Capabilities | Primary Functions |
|:--:|:---|:---|:---|
| **1** | **Data Ingestion & Pre-Processing** | Smart schema validation, missing data imputation, assumption checking, Box-Cox transformation, Chi-square Mendelian segregation | [`import_field_data()`](https://lunganlungpg.github.io/agribiostat/reference/import_field_data.md), [`declare_hypothesis()`](https://lunganlungpg.github.io/agribiostat/reference/declare_hypothesis.md), [`check_assumptions()`](https://lunganlungpg.github.io/agribiostat/reference/check_assumptions.md), [`auto_transform()`](https://lunganlungpg.github.io/agribiostat/reference/auto_transform.md), [`chi_square_segregation()`](https://lunganlungpg.github.io/agribiostat/reference/chi_square_segregation.md) |
| **2** | **Field Layout Engine** | Complete experimental designs, spatial field maps, randomization seeds, multi-strata error partitioning ANOVA | [`design_crd()`](https://lunganlungpg.github.io/agribiostat/reference/design_crd.md), [`design_rcbd()`](https://lunganlungpg.github.io/agribiostat/reference/design_rcbd.md), [`design_latin_square()`](https://lunganlungpg.github.io/agribiostat/reference/design_latin_square.md), [`design_factorial()`](https://lunganlungpg.github.io/agribiostat/reference/design_factorial.md), [`design_split_plot()`](https://lunganlungpg.github.io/agribiostat/reference/design_split_plot.md), [`design_alpha_lattice()`](https://lunganlungpg.github.io/agribiostat/reference/design_alpha_lattice.md), [`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md), [`plot_field_layout()`](https://lunganlungpg.github.io/agribiostat/reference/plot_field_layout.md) |
| **3** | **Breeding & Genetics** | Genotype × Environment (G×E) models, AMMI biplots, variance component estimation, broad-sense heritability ($`H^2`$), GWAS | [`fit_ammi()`](https://lunganlungpg.github.io/agribiostat/reference/fit_ammi.md), [`analyze_gxe()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_gxe.md), [`plot_ammi_biplot()`](https://lunganlungpg.github.io/agribiostat/reference/plot_ammi_biplot.md), [`calc_heritability()`](https://lunganlungpg.github.io/agribiostat/reference/calc_heritability.md), [`run_basic_gwas()`](https://lunganlungpg.github.io/agribiostat/reference/run_basic_gwas.md), [`plot_manhattan()`](https://lunganlungpg.github.io/agribiostat/reference/plot_manhattan.md), [`plot_qq_gwas()`](https://lunganlungpg.github.io/agribiostat/reference/plot_qq_gwas.md) |
| **4** | **Mean Separation** | Duncan’s Multiple Range Test (DMRT), Tukey’s Honestly Significant Difference, Dunnett’s control comparison, Orthogonal contrasts | [`dmrt()`](https://lunganlungpg.github.io/agribiostat/reference/dmrt.md), [`tukey_hsd()`](https://lunganlungpg.github.io/agribiostat/reference/tukey_hsd.md), [`dunnett_test()`](https://lunganlungpg.github.io/agribiostat/reference/dunnett_test.md), [`mean_separation()`](https://lunganlungpg.github.io/agribiostat/reference/mean_separation.md), [`assign_letters()`](https://lunganlungpg.github.io/agribiostat/reference/assign_letters.md), [`plot_means()`](https://lunganlungpg.github.io/agribiostat/reference/plot_means.md), [`plot_tukey()`](https://lunganlungpg.github.io/agribiostat/reference/plot_tukey.md) |
| **5** | **Phylogenetics** | Sequence alignment, Kimura-2P/Jukes-Cantor distance matrices, NJ & ML tree inference, bootstrap consensus, tree rerooting | [`read_fasta()`](https://lunganlungpg.github.io/agribiostat/reference/read_fasta.md), [`align_sequences()`](https://lunganlungpg.github.io/agribiostat/reference/align_sequences.md), [`compute_distance_matrix()`](https://lunganlungpg.github.io/agribiostat/reference/compute_distance_matrix.md), [`build_tree_nj()`](https://lunganlungpg.github.io/agribiostat/reference/build_tree_nj.md), [`build_tree_ml()`](https://lunganlungpg.github.io/agribiostat/reference/build_tree_ml.md), [`bootstrap_tree()`](https://lunganlungpg.github.io/agribiostat/reference/bootstrap_tree.md), [`plot_phylo()`](https://lunganlungpg.github.io/agribiostat/reference/plot_phylo.md) |
| **6** | **Thesis Assembly & Export** | Automated scientific prose synthesis for Methods, APA/Markdown/LaTeX tables, high-resolution figures, reproducible thesis bundle | [`generate_methods_text()`](https://lunganlungpg.github.io/agribiostat/reference/generate_methods_text.md), [`export_results_table()`](https://lunganlungpg.github.io/agribiostat/reference/export_results_table.md), [`export_figure()`](https://lunganlungpg.github.io/agribiostat/reference/export_figure.md), [`compile_report()`](https://lunganlungpg.github.io/agribiostat/reference/compile_report.md), [`thesis_template_methods()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_methods.md) |

------------------------------------------------------------------------

## 🚀 Installation

Install the development version from GitHub using `pak` (recommended) or
`devtools`:

``` r

# Option 1: Using pak (fastest)
# install.packages("pak")
pak::pak("lunganlungpg/agribiostat")

# Option 2: Using devtools / remotes
# install.packages("devtools")
devtools::install_github("lunganlungpg/agribiostat")
```

------------------------------------------------------------------------

## ⚡ Quick Start Walkthrough

### 1. Experimental Design & Field Layout (Module 2)

``` r

library(agristat)

# Generate a Randomized Complete Block Design (RCBD)
rcbd <- design_rcbd(
  treatments = c("Variety_A", "Variety_B", "Variety_C", "Check_Control"),
  blocks     = 4L,
  seed       = 101L
)

# Visualize the field trial plot map
plot_field_layout(rcbd)

# Inspect the layout table
head(rcbd$layout)
```

### 2. Statistical Analysis & Assumption Diagnostics (Modules 1 & 2)

``` r

# Simulate response yield data
set.seed(42)
df <- rcbd$layout
df$yield <- rnorm(nrow(df), mean = 6.2, sd = 0.75)

# Verify ANOVA assumptions (normality, homoscedasticity)
assumptions <- check_assumptions(df$yield, groups = df$treatment)
print(assumptions)

# Perform ANOVA with correct error term stratification
aov_model <- analyze_design(rcbd, response = "yield", data = df)
summary(aov_model)
```

### 3. Post-Hoc Mean Separation (Module 4)

``` r

# Compute treatment means and run Duncan's Multiple Range Test (DMRT)
means_vec <- tapply(df$yield, df$treatment, mean)
duncan_res <- dmrt(
  means = means_vec,
  mse   = deviance(aov_model$model) / df.residual(aov_model$model),
  df    = df.residual(aov_model$model),
  n     = 4,
  alpha = 0.05
)

# Print means with compact letter display (e.g., 'a', 'ab', 'b')
print(duncan_res)

# Plot publication-ready mean comparison chart with error bars & letters
plot_means(duncan_res, x_label = "Variety", y_label = "Yield (t/ha)")
```

### 4. Breeding Analytics: AMMI & Heritability (Module 3)

``` r

# Multi-environment trial: GxE interaction & AMMI model
set.seed(7)
met <- expand.grid(rep = 1:4, genotype = paste0("G", 1:10), environment = 2021:2023)
met$yield <- 5 + rnorm(10, 0, 0.6)[met$genotype] +
  rnorm(30, 0, 0.4)[interaction(met$genotype, met$environment)] + rnorm(120, 0, 0.5)

analyze_gxe(met, response = "yield")$anova_table
ammi_fit <- fit_ammi(met, response = "yield")
plot_ammi_biplot(ammi_fit)

# Broad-sense heritability (H²) with a confidence interval, from one environment
one <- subset(met, environment == 2021)
ms  <- anova(lm(yield ~ genotype + factor(rep), data = one))[["Mean Sq"]]
h2  <- calc_heritability(
  data.frame(source = c("genotype", "residual"), variance = c((ms[1] - ms[3]) / 4, ms[3])),
  n_genotypes = 10, n_rep = 4
)
print(h2)
```

### 5. Automated Thesis & Report Generation (Module 6)

``` r

# Automatically write the statistical methodology in academic prose
methods_doc <- generate_methods_text(rcbd, aov_model, duncan_res)
cat(methods_doc$text)

# Export publication-ready tables in LaTeX or Markdown
export_results_table(aov_model, format = "markdown")

# Compile a report with the methods text and the tables
compile_report(
  methods_text_obj = methods_doc,
  results_tables   = list(ANOVA = aov_model, Means = duncan_res),
  output_file      = "report.html",
  title            = "Yield Evaluation Across Agronomic Cultivars"
)
```

------------------------------------------------------------------------

## 📚 In-Depth Vignettes

Explore the step-by-step guides for each research domain:

1.  [**01: Data Ingestion &
    Pre-Processing**](https://lunganlungpg.github.io/agribiostat/vignettes/01-data-ingestion.Rmd)
    — Hypothesis tracking, missing values, and Box-Cox transformations.
2.  [**02: Field
    Designs**](https://lunganlungpg.github.io/agribiostat/vignettes/02-field-designs.Rmd)
    — In-depth tutorial covering CRD, RCBD, Split-Plot, Strip-Plot, and
    Alpha-Lattice designs.
3.  [**03: Genetics &
    GWAS**](https://lunganlungpg.github.io/agribiostat/vignettes/03-genetics-gwas.Rmd)
    — Multi-environment G×E modeling, AMMI biplots, heritability, and
    GWAS Manhattan plots.
4.  [**04: Mean
    Separation**](https://lunganlungpg.github.io/agribiostat/vignettes/04-mean-separation.Rmd)
    — Detailed comparison of DMRT, Tukey’s HSD, Dunnett’s test, and
    orthogonal contrasts.
5.  [**05:
    Phylogenetics**](https://lunganlungpg.github.io/agribiostat/vignettes/05-phylogenetics.Rmd)
    — DNA/protein sequence alignment, Neighbor-Joining, and Maximum
    Likelihood trees.
6.  [**06: Thesis Assembly &
    Export**](https://lunganlungpg.github.io/agribiostat/vignettes/06-thesis-export.Rmd)
    — Exporting APA/LaTeX tables, high-DPI figures, and compiling
    complete research theses.

------------------------------------------------------------------------

## 🛠️ Requirements & Dependencies

- **R**: `>= 4.1.0`
- **Core Dependencies**: `ggplot2`, `readr`, `rlang`, `sf`, `car`,
  `lme4`, `mvtnorm`, `ape`, `phangorn`
- **Optional / Suggested**: `testthat`, `knitr`, `rmarkdown`, `pkgdown`,
  `ggtree`, `officer`, `flextable`

------------------------------------------------------------------------

## 📖 Citation

If you use `agristat` in your agricultural research, field trials, or
graduate thesis, please cite:

``` bibtex
@manual{agristat2026,
  title  = {agristat: Comprehensive Biostatistical Suite for Agricultural and Genetic Research},
  author = {Lunganlung P G },
  year   = {2026},
  note   = {R package version 1.0.0},
  url    = {https://github.com/lunganlungpg/agribiostat}
}
```

------------------------------------------------------------------------

## 📄 License

This project is licensed under the **GNU General Public License v3.0
(GPL-3.0)** — see the
[LICENSE](https://lunganlungpg.github.io/agribiostat/LICENSE) file for
details.
