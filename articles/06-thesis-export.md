# 06 — Thesis Assembly & Export

``` r

library(agristat)
```

## Introduction

Module 6 of **agristat** automates the final step of an agricultural
research workflow: assembling thesis chapters and exporting
publication-ready outputs. The module provides:

| Function | Purpose |
|----|----|
| [`generate_methods_text()`](https://lunganlungpg.github.io/agribiostat/reference/generate_methods_text.md) | Auto-generate a methods-section paragraph |
| [`export_results_table()`](https://lunganlungpg.github.io/agribiostat/reference/export_results_table.md) | Format results as Markdown / HTML / LaTeX / CSV |
| [`export_figure()`](https://lunganlungpg.github.io/agribiostat/reference/export_figure.md) | Save ggplot2 or base-R plots in publication formats |
| [`generate_appendix()`](https://lunganlungpg.github.io/agribiostat/reference/generate_appendix.md) | Produce appendix with descriptive stats & assumption tests |
| [`compile_report()`](https://lunganlungpg.github.io/agribiostat/reference/compile_report.md) | Assemble all components into one Rmd/Markdown report |
| [`thesis_template_methods()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_methods.md) | Methods-section template with fill-in placeholders |
| [`thesis_template_results()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_results.md) | Results-section template |
| [`thesis_template_discussion()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_discussion.md) | Discussion-section template |
| [`fill_template()`](https://lunganlungpg.github.io/agribiostat/reference/fill_template.md) | Replace `{placeholder}` tokens with actual values |

------------------------------------------------------------------------

## 1 Shared Example Data

We use a simple rice-yield trial throughout this vignette.

``` r

set.seed(2024)

# Experimental design
rcbd_design <- design_rcbd(
  treatments = c("A", "B", "C", "D"),
  blocks     = 5L,
  seed       = 2024L
)

# Attach simulated yield to the randomised layout
field_data <- rcbd_design$layout
set.seed(2024)
mean_yields <- c(A = 4.2, B = 3.8, C = 4.9, D = 3.5)
field_data$yield <- mean_yields[field_data$treatment] + rnorm(nrow(field_data), 0, 0.4)

# For convenience, also keep a plain data frame with original variety labels
plain_data <- data.frame(
  yield   = field_data$yield,
  variety = field_data$treatment,
  block   = field_data$block
)

# ANOVA
aov_result <- analyze_design(
  design   = rcbd_design,
  response = "yield",
  data     = field_data
)

# DMRT post-hoc
variety_means <- tapply(plain_data$yield, plain_data$variety, mean)
dmrt_result   <- dmrt(variety_means, mse = 0.16, df = 12, n = 5)
```

------------------------------------------------------------------------

## 2 Generating the Methods Text

[`generate_methods_text()`](https://lunganlungpg.github.io/agribiostat/reference/generate_methods_text.md)
inspects the design object and automatically writes a methods paragraph.

``` r

mt <- generate_methods_text(
  design_obj  = rcbd_design,
  analysis_obj = aov_result,
  posthoc_obj  = dmrt_result,
  software     = TRUE
)

cat(mt$text)
#> The experiment was laid out as a Randomised Complete Block Design (RCBD) with 4 treatments and 5 replications arranged in 5 blocks. The statistical model was: y_ij = mu + tau_i + beta_j + epsilon_ij. Analysis of variance (ANOVA) was performed on yield using the `analyze_design()` function in agristat. Treatment differences were considered significant at P <= 0.05. Significant treatment means were separated using Duncan's Multiple Range Test (DMRT) at the 5% significance level (Duncan, 1955). All statistical analyses were carried out in R version 4.6.2 (Diversified Portfolio) using the packages: agristat (v1.0.1), ggplot2 (v4.0.5), stats (v4.6.2). Figures were produced with ggplot2 (Wickham, 2016).
```

The object has three named sections and a references vector:

``` r

names(mt$sections)
#> [1] "design_description"   "analysis_description" "software_note"
mt$references
#> [1] "R Core Team (2024). R: A language and environment for statistical computing. R Foundation for Statistical Computing, Vienna, Austria."
#> [2] "Wickham, H. (2016). ggplot2: Elegant Graphics for Data Analysis. Springer-Verlag New York."                                           
#> [3] "Duncan, D.B. (1955). Multiple range and multiple F tests. Biometrics, 11, 1-42."
```

------------------------------------------------------------------------

## 3 Exporting Results Tables

### 3.1 ANOVA Table

``` r

cat(export_results_table(aov_result, format = "markdown"))
#> | Source      | Df | SS    | MS     | F value | p value  | Sig. |
#> | ----------- | -- | ----- | ------ | ------- | -------- | ---- |
#> | treatment   |  3 | 5.284 | 1.7610 | 8.675   | 0.002473 | **   |
#> | block       |  4 | 1.480 | 0.3699 | 1.822   | 0.189500 | ns   |
#> | Residuals   | 12 | 2.437 | 0.2030 | NA      | NA       |      |
```

### 3.2 Means & Letter Groups

``` r

cat(export_results_table(dmrt_result, format = "markdown"))
#> | treatment | mean  | letters |
#> | --------- | ----- | ------- |
#> | C         | 4.745 | a       |
#> | A         | 4.149 | b       |
#> | D         | 3.588 | c       |
#> | B         | 3.442 | c       |
```

### 3.3 HTML Table

``` r

cat(export_results_table(dmrt_result, format = "html"))
```

| treatment | mean  | letters |
|-----------|-------|---------|
| C         | 4.745 | a       |
| A         | 4.149 | b       |
| D         | 3.588 | c       |
| B         | 3.442 | c       |

### 3.4 LaTeX Table (for inclusion in `.tex` files)

``` r

cat(export_results_table(aov_result, format = "latex"))
#> \begin{tabular}{l l l l l l l}
#> \hline
#> Source & Df & SS & MS & F value & p value & Sig. \\
#> \hline
#> treatment   &  3 & 5.284 & 1.7610 & 8.675 & 0.002473 & ** \\
#> block       &  4 & 1.480 & 0.3699 & 1.822 & 0.189500 & ns \\
#> Residuals   & 12 & 2.437 & 0.2030 & NA & NA &  \\
#> \hline
#> \end{tabular}
```

### 3.5 CSV Export

``` r

cat(export_results_table(dmrt_result, format = "csv"))
#> treatment,mean,letters
#> C,4.745,a
#> A,4.149,b
#> D,3.588,c
#> B,3.442,c
```

### 3.6 Writing to a File

``` r

export_results_table(
  aov_result,
  format = "markdown",
  file   = "anova_table.md"
)
```

------------------------------------------------------------------------

## 4 Exporting Figures

### 4.1 Saving a ggplot2 Figure

``` r

library(ggplot2)

p <- ggplot(plain_data, aes(variety, yield, fill = variety)) +
  geom_boxplot(alpha = 0.7) +
  labs(title = "Grain Yield by Variety", x = "Variety",
       y = "Yield (t/ha)") +
  theme_classic()

info <- export_figure(
  plot_obj = p,
  file     = "yield_boxplot",
  format   = "png",
  width    = 7,
  height   = 5,
  dpi      = 300,
  title    = "Figure 1: Grain Yield by Rice Variety"
)

cat("Saved:", info$file_path, "\n")
cat("Size:", info$size_kb, "KB\n")
```

### 4.2 Supported Formats

| `format` | Description                                        |
|----------|----------------------------------------------------|
| `"png"`  | Raster; default for on-screen and Word             |
| `"pdf"`  | Vector; ideal for LaTeX-based theses               |
| `"svg"`  | Scalable vector; good for HTML reports             |
| `"eps"`  | Encapsulated PostScript; required by some journals |

------------------------------------------------------------------------

## 5 Generating an Appendix

[`generate_appendix()`](https://lunganlungpg.github.io/agribiostat/reference/generate_appendix.md)
creates three appendix sections automatically:

``` r

app <- generate_appendix(
  data         = field_data,
  design_obj   = rcbd_design,
  analysis_obj = aov_result
)
#> Warning: Unrecognised result object type; returning coerced data frame.

cat("Observations:", app$n_obs, "\n")
#> Observations: 20
cat("Missing values:", app$n_missing, "\n")
#> Missing values: 0
cat("Sections:", paste(names(app$sections), collapse = ", "), "\n")
#> Sections: data_summary, assumption_tests, raw_data_table
```

### Appendix A — Data Summary

``` r

cat(app$sections$data_summary)
```

## Appendix A: Data Summary

**Total observations:** 20  
**Total missing values:** 0

### Descriptive Statistics

| Variable | N   | Missing | Mean   | SD     | Min  | Max    |
|----------|-----|---------|--------|--------|------|--------|
| plot_id  | 20  | 0       | 10.500 | 5.9160 | 1.00 | 20.000 |
| row      | 20  | 0       | 3.000  | 1.4510 | 1.00 | 5.000  |
| column   | 20  | 0       | 2.500  | 1.1470 | 1.00 | 4.000  |
| yield    | 20  | 0       | 3.981  | 0.6959 | 2.49 | 5.363  |

### Appendix B — Assumption Tests

``` r

cat(app$sections$assumption_tests)
```

## Appendix B: Assumption Tests

### Normality of Residuals (Shapiro-Wilk)

| Test         | Statistic | p.value | Result                     |
|--------------|-----------|---------|----------------------------|
| Shapiro-Wilk | 0.9628    | 0.6011  | Normal (fail to reject H0) |

*Residuals are consistent with normality (p \>= 0.05).*

------------------------------------------------------------------------

## 6 Using Thesis Templates

### 6.1 Methods Template

Templates contain `{placeholder}` tokens that you fill with real values
using
[`fill_template()`](https://lunganlungpg.github.io/agribiostat/reference/fill_template.md).

``` r

tmpl_m <- thesis_template_methods(
  design_type    = "rcbd",
  analysis_type  = "anova",
  experiment_type = "plant"
)

# See the available placeholders
tmpl_m$placeholders
#> [1] "n_treatments"       "n_replicates"       "n_total"           
#> [4] "design_description" "model_formula"      "software_versions" 
#> [7] "citations"
```

``` r

filled_methods <- fill_template(tmpl_m, list(
  n_treatments       = 4,
  n_replicates       = 5,
  n_total            = 20,
  design_description = paste(
    "Treatments (four rice varieties: A, B, C, D) were laid out in",
    "five randomised complete blocks."
  ),
  model_formula      = "y_{ij} = \\mu + \\tau_i + \\beta_j + \\varepsilon_{ij}",
  software_versions  = paste0("R ", R.version$major, ".", R.version$minor),
  citations          = "R Core Team (2024)."
))

cat(filled_methods)
#> ## 3. Materials and Methods
#> 
#> ### 3.1 Experimental Design
#> 
#> The experiment was conducted as a **Randomised Complete Block Design (RCBD)** with 4 treatments and 5 replications, giving a total of 20 experimental plots. Treatments (four rice varieties: A, B, C, D) were laid out in five randomised complete blocks.
#> 
#> ### 3.2 Statistical Analysis
#> 
#> Data were subjected to analysis of variance (ANOVA) using the statistical model:
#> 
#> $$
#> y_{ij} = \mu + \tau_i + \beta_j + \varepsilon_{ij}
#> $$
#> 
#> where $\mu$ is the overall mean, $\tau_i$ is the treatment effect, and $\varepsilon_{ij}$ is the random error term assumed to be independently and normally distributed with mean zero and constant variance.
#> 
#> Significance was declared at $P \leq 0.05$. Mean separation was performed using an appropriate post-hoc test.
#> 
#> ### 3.3 Software
#> 
#> All analyses were performed using R 4.6.2. R Core Team (2024).
```

### 6.2 Results Template

``` r

tmpl_r  <- thesis_template_results(include_posthoc = TRUE)
tmpl_r$placeholders
#>  [1] "anova_significance" "response_variable"  "table_number"      
#>  [4] "anova_table"        "min_mean"           "max_mean"          
#>  [7] "means_letters"      "figure_number"      "figure_caption"    
#> [10] "interpretation"
```

``` r

anova_tbl <- export_results_table(aov_result, format = "markdown")
means_tbl <- export_results_table(dmrt_result, format = "markdown")

filled_results <- fill_template(tmpl_r, list(
  anova_significance = "significant",
  response_variable  = "grain yield",
  table_number       = "1",
  anova_table        = anova_tbl,
  min_mean           = round(min(variety_means), 2),
  max_mean           = round(max(variety_means), 2),
  means_letters      = means_tbl,
  figure_number      = "1",
  figure_caption     = "Boxplot of grain yield by variety.",
  interpretation     = paste(
    "Variety C produced the highest yield while Variety D was the lowest.",
    "All pairwise differences were significant at P <= 0.05."
  )
))

cat(filled_results)
#> ## 4. Results
#> 
#> ### 4.1 Analysis of Variance
#> 
#> The ANOVA revealed significant differences among treatments for grain yield (Table 1).
#> 
#> | Source      | Df | SS    | MS     | F value | p value  | Sig. |
#> | ----------- | -- | ----- | ------ | ------- | -------- | ---- |
#> | treatment   |  3 | 5.284 | 1.7610 | 8.675   | 0.002473 | **   |
#> | block       |  4 | 1.480 | 0.3699 | 1.822   | 0.189500 | ns   |
#> | Residuals   | 12 | 2.437 | 0.2030 | NA      | NA       |      |
#> 
#> ### 4.2 Mean Separation
#> 
#> Treatment means ranged from 3.44 to 4.75. | treatment | mean  | letters |
#> | --------- | ----- | ------- |
#> | C         | 4.745 | a       |
#> | A         | 4.149 | b       |
#> | D         | 3.588 | c       |
#> | B         | 3.442 | c       |
#> 
#> _Figure 1: Boxplot of grain yield by variety._
#> 
#> ### 4.3 Summary
#> 
#> Variety C produced the highest yield while Variety D was the lowest. All pairwise differences were significant at P <= 0.05.
```

### 6.3 Discussion Template

``` r

tmpl_d <- thesis_template_discussion(
  topic               = "grain_yield",
  include_limitations = TRUE
)

filled_disc <- fill_template(tmpl_d, list(
  key_findings        = "Significant variety effects on grain yield were observed (P < 0.05).",
  comparison_literature = "These results are consistent with previous reports of variety C superiority (Smith et al., 2020).",
  implications        = "Variety C should be recommended for adoption in similar agro-ecological zones.",
  limitations         = "The trial was conducted in a single season; multi-season validation is needed.",
  conclusion          = "Variety C significantly outyielded all other entries in this study."
))

cat(filled_disc)
#> ## 5. Discussion
#> 
#> ### 5.1 Interpretation of Key Findings
#> 
#> The present study investigated grain yield under the experimental conditions described. Significant variety effects on grain yield were observed (P < 0.05).
#> 
#> ### 5.2 Comparison with the Literature
#> 
#> These results are consistent with previous reports of variety C superiority (Smith et al., 2020).
#> 
#> ### 5.3 Practical Implications
#> 
#> Variety C should be recommended for adoption in similar agro-ecological zones.
#> 
#> ### 5.4 Limitations
#> 
#> The trial was conducted in a single season; multi-season validation is needed.
#> 
#> ### 5.5 Conclusion
#> 
#> Variety C significantly outyielded all other entries in this study.
```

------------------------------------------------------------------------

## 7 Compiling a Complete Report

[`compile_report()`](https://lunganlungpg.github.io/agribiostat/reference/compile_report.md)
assembles all components into a single Rmd document and renders it if
**rmarkdown** is available.

``` r

res <- compile_report(
  methods_text_obj = mt,
  results_tables   = list(
    "ANOVA Table"  = export_results_table(aov_result,  format = "markdown"),
    "Means Table"  = export_results_table(dmrt_result, format = "markdown")
  ),
  figures          = c("yield_boxplot.png"),
  appendix_obj     = app,
  output_file      = "rice_yield_report",
  template         = "html",
  title            = "Rice Variety Yield Trial — Statistical Analysis",
  author           = "A. Researcher",
  date             = format(Sys.Date(), "%d %B %Y")
)

cat("Report written to:", res$output_file, "\n")
cat("Sections included:", paste(res$sections_included, collapse = ", "), "\n")
```

------------------------------------------------------------------------

## Summary

The Module 6 workflow in agristat follows these steps:

1.  **Design** — create a layout with
    [`design_rcbd()`](https://lunganlungpg.github.io/agribiostat/reference/design_rcbd.md)
    etc.
2.  **Analyse** — run
    [`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md)
    and post-hoc tests.
3.  **Methods text** —
    [`generate_methods_text()`](https://lunganlungpg.github.io/agribiostat/reference/generate_methods_text.md)
    → paste into thesis.
4.  **Tables** —
    [`export_results_table()`](https://lunganlungpg.github.io/agribiostat/reference/export_results_table.md)
    in the format your document needs.
5.  **Figures** —
    [`export_figure()`](https://lunganlungpg.github.io/agribiostat/reference/export_figure.md)
    for publication-quality images.
6.  **Appendix** —
    [`generate_appendix()`](https://lunganlungpg.github.io/agribiostat/reference/generate_appendix.md)
    for supporting materials.
7.  **Templates** — use `thesis_template_*()` +
    [`fill_template()`](https://lunganlungpg.github.io/agribiostat/reference/fill_template.md)
    for a consistent academic writing style.
8.  **Report** —
    [`compile_report()`](https://lunganlungpg.github.io/agribiostat/reference/compile_report.md)
    to bundle everything automatically.
