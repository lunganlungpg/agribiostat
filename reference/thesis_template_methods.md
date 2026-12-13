# Methods-Section Thesis Template

Returns a professional academic **methods section** template for a given
experimental design and analysis type. The template contains
placeholders of the form `{placeholder_name}` that can be filled using
[`fill_template()`](https://lunganlungpg.github.io/agribiostat/reference/fill_template.md).

## Usage

``` r
thesis_template_methods(
  design_type = "rcbd",
  analysis_type = "anova",
  experiment_type = "plant"
)
```

## Arguments

- design_type:

  Character. One of `"crd"`, `"rcbd"`, `"factorial"`, `"split_plot"`, or
  `"latin_square"`. Default `"rcbd"`.

- analysis_type:

  Character. One of `"anova"`, `"mixed"`, or `"gwas"`. Default
  `"anova"`.

- experiment_type:

  Character. Context label, e.g. `"plant"` (default) or `"animal"`.
  Affects generic language in the template.

## Value

An S3 object of class `"thesis_template"` with components:

- `text`:

  Character string. Markdown template with placeholders.

- `placeholders`:

  Character vector of placeholder names (without braces).

- `section`:

  `"methods"`.

- `design_type`:

  The `design_type` argument.

## See also

[`fill_template()`](https://lunganlungpg.github.io/agribiostat/reference/fill_template.md),
[`generate_methods_text()`](https://lunganlungpg.github.io/agribiostat/reference/generate_methods_text.md)

## Examples

``` r
tmpl <- thesis_template_methods(design_type = "rcbd")
cat(tmpl$text)
#> ## 3. Materials and Methods
#> 
#> ### 3.1 Experimental Design
#> 
#> The experiment was conducted as a **Randomised Complete Block Design (RCBD)** with {n_treatments} treatments and {n_replicates} replications, giving a total of {n_total} experimental plots. {design_description}
#> 
#> ### 3.2 Statistical Analysis
#> 
#> Data were subjected to analysis of variance (ANOVA) using the statistical model:
#> 
#> $$
#> {model_formula}
#> $$
#> 
#> where $\mu$ is the overall mean, $\tau_i$ is the treatment effect, and $\varepsilon_{ij}$ is the random error term assumed to be independently and normally distributed with mean zero and constant variance.
#> 
#> Significance was declared at $P \leq 0.05$. Mean separation was performed using an appropriate post-hoc test.
#> 
#> ### 3.3 Software
#> 
#> All analyses were performed using {software_versions}. {citations}

# Fill placeholders
filled <- fill_template(tmpl, list(
  n_treatments      = 5,
  n_replicates      = 4,
  design_description = "The experiment was arranged in an RCBD.",
  model_formula      = "y_ij = mu + tau_i + beta_j + epsilon_ij",
  software_versions  = "R 4.3.0",
  citations          = "R Core Team (2024)."
))
cat(filled)
#> ## 3. Materials and Methods
#> 
#> ### 3.1 Experimental Design
#> 
#> The experiment was conducted as a **Randomised Complete Block Design (RCBD)** with 5 treatments and 4 replications, giving a total of {n_total} experimental plots. The experiment was arranged in an RCBD.
#> 
#> ### 3.2 Statistical Analysis
#> 
#> Data were subjected to analysis of variance (ANOVA) using the statistical model:
#> 
#> $$
#> y_ij = mu + tau_i + beta_j + epsilon_ij
#> $$
#> 
#> where $\mu$ is the overall mean, $\tau_i$ is the treatment effect, and $\varepsilon_{ij}$ is the random error term assumed to be independently and normally distributed with mean zero and constant variance.
#> 
#> Significance was declared at $P \leq 0.05$. Mean separation was performed using an appropriate post-hoc test.
#> 
#> ### 3.3 Software
#> 
#> All analyses were performed using R 4.3.0. R Core Team (2024).
```
