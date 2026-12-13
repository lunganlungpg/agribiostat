# Fill Placeholders in a Thesis Template

Replaces `{placeholder}` tokens in a `thesis_template` object with the
supplied values, returning a single character string ready for inclusion
in a report or document.

## Usage

``` r
fill_template(template_obj, values)
```

## Arguments

- template_obj:

  A `thesis_template` object produced by
  [`thesis_template_methods()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_methods.md),
  [`thesis_template_results()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_results.md),
  or
  [`thesis_template_discussion()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_discussion.md).

- values:

  A named list mapping placeholder names (without braces) to replacement
  character strings (or values coercible to character).

## Value

A character string with all matching placeholders replaced. Unmatched
placeholders are left as-is.

## See also

[`thesis_template_methods()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_methods.md),
[`thesis_template_results()`](https://lunganlungpg.github.io/agribiostat/reference/thesis_template_results.md)

## Examples

``` r
tmpl <- thesis_template_methods(design_type = "crd")
filled <- fill_template(tmpl, list(
  n_treatments       = 4,
  n_replicates       = 5,
  n_total            = 20,
  design_description = "Treatments were randomly assigned to pots.",
  model_formula      = "y_{ij} = mu + tau_i + epsilon_{ij}",
  software_versions  = "R 4.3.0 (agristat v1.0.0)",
  citations          = "R Core Team (2024)."
))
cat(filled)
#> ## 3. Materials and Methods
#> 
#> ### 3.1 Experimental Design
#> 
#> The experiment was conducted as a **Completely Randomised Design (CRD)** with 4 treatments and 5 replications, giving a total of 20 experimental plots. Treatments were randomly assigned to pots.
#> 
#> ### 3.2 Statistical Analysis
#> 
#> Data were subjected to analysis of variance (ANOVA) using the statistical model:
#> 
#> $$
#> y_{ij} = mu + tau_i + epsilon_{ij}
#> $$
#> 
#> where $\mu$ is the overall mean, $\tau_i$ is the treatment effect, and $\varepsilon_{ij}$ is the random error term assumed to be independently and normally distributed with mean zero and constant variance.
#> 
#> Significance was declared at $P \leq 0.05$. Mean separation was performed using an appropriate post-hoc test.
#> 
#> ### 3.3 Software
#> 
#> All analyses were performed using R 4.3.0 (agristat v1.0.0). R Core Team (2024).
```
