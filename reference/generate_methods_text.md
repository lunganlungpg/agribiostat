# Generate a Methods-Section Paragraph

Automatically constructs a publication-quality methods paragraph from a
design object and optional analysis/post-hoc objects. The text is
suitable for direct inclusion in a thesis or journal article methods
section.

## Usage

``` r
generate_methods_text(
  design_obj,
  analysis_obj = NULL,
  posthoc_obj = NULL,
  software = TRUE
)
```

## Arguments

- design_obj:

  An experimental design or analysis object. Accepted classes include
  `field_design` (and its subclasses such as `crd_design`,
  `rcbd_design`, etc.), `agristat_aov`, `gxe_result`, `ammi_result`, and
  `gwas_result`. A bare named list containing a `$design` slot is also
  accepted.

- analysis_obj:

  Optional. An `agristat_aov` object produced by
  [`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md).
  When provided, the analysis model is included in the text.

- posthoc_obj:

  Optional. A post-hoc result object (`dmrt_result`, `tukey_hsd_result`,
  `dunnett_result`, or `mean_separation_result`). When provided, the
  post-hoc procedure is described.

- software:

  Logical. If `TRUE` (default) a software note citing the R version and
  key packages is appended.

## Value

An S3 object of class `"methods_text"` with components:

- `text`:

  Character string. Full methods paragraph ready for pasting into a
  document.

- `sections`:

  Named list with elements `design_description`, `analysis_description`,
  and `software_note`.

- `references`:

  Character vector of suggested citations.

## See also

[`thesis_template_methods()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_methods.md),
[`fill_template()`](https://lunganlungpg.github.io/agribiostat/reference/fill_template.md)

## Examples

``` r
d <- design_rcbd(
  treatments = c("Control", "T1", "T2", "T3"),
  blocks     = 4L,
  seed       = 1L
)
mt <- generate_methods_text(d)
cat(mt$text)
#> The experiment was laid out as a Randomised Complete Block Design (RCBD) with 4 treatments and 4 replications arranged in 4 blocks. The statistical model was: y_ij = mu + tau_i + beta_j + epsilon_ij. Data were analysed by analysis of variance (ANOVA) at P <= 0.05. All statistical analyses were carried out in R version 4.6.2 (Diversified Portfolio) using the packages: agristat (v1.0.1), ggplot2 (v4.0.5), stats (v4.6.2). Figures were produced with ggplot2 (Wickham, 2016).
```
