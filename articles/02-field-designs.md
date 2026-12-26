# Field Layout Engine: CRD, RCBD, Factorial, Split-Plot, and Latin Square Designs

## Introduction

Module 2 of the **agristat** package provides a complete toolkit for
generating and analysing common experimental designs in agricultural
research:

- **CRD** — Completely Randomised Design  
- **RCBD** — Randomised Complete Block Design  
- **Factorial** — 2-way, 3-way, and n-way factorial designs  
- **Split-Plot** — Split-plot, split-split-plot, and strip-plot
  designs  
- **Latin Square** — Two-way blocking with row and column control

Every `design_*()` function returns an S3 object of class `field_design`
that stores the plot-level layout, error structure, and metadata. The
[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md)
dispatcher automatically selects the correct ANOVA model for each design
type.

------------------------------------------------------------------------

## 1. Completely Randomised Design (CRD)

A CRD is appropriate when experimental material is homogeneous.
Treatments are assigned to plots in a completely random order with no
blocking.

``` r

d_crd <- design_crd(
  treatments = c("Control", "Low-N", "High-N"),
  replicates = 4L,
  seed       = 42L
)
print(d_crd)
#> Field Design: CRD
#>   Treatments  : 3 (Control, Low-N, High-N)
#>   Blocks      : NA
#>   Replications: 4
#>   Plots       : 12
#>   Seed        : 42
```

### Visualise the layout

``` r

plot_field_layout(d_crd, title = "CRD: Nitrogen Treatments")
```

![](02-field-designs_files/figure-html/crd-plot-1.png)

### Simulate data and run ANOVA

``` r

set.seed(1L)
df_crd         <- d_crd$layout
df_crd$yield   <- c(
  rnorm(4, mean = 3.2, sd = 0.4),   # Control
  rnorm(4, mean = 4.1, sd = 0.4),   # Low-N
  rnorm(4, mean = 5.0, sd = 0.4)    # High-N
)
result_crd <- analyze_design(d_crd, response = "yield", data = df_crd)
summary(result_crd)
#> agristat ANOVA Summary -- Design: CRD
#>             Df Sum Sq Mean Sq F value Pr(>F)
#> treatment    2  0.284  0.1419   0.147  0.865
#> Residuals    9  8.689  0.9654
```

### Diagnostic plots

``` r

plot_anova_diagnostics(result_crd, which = 1:2)
```

![](02-field-designs_files/figure-html/crd-diag-1.png)![](02-field-designs_files/figure-html/crd-diag-2.png)

------------------------------------------------------------------------

## 2. Randomised Complete Block Design (RCBD)

RCBD is used when there is a known source of field variation (e.g., a
soil fertility gradient). Each block contains one complete set of
treatments.

``` r

d_rcbd <- design_rcbd(
  treatments = c("V1", "V2", "V3", "V4"),
  blocks     = 4L,
  seed       = 7L
)
print(d_rcbd)
#> Field Design: RCBD
#>   Treatments  : 4 (V1, V2, V3, V4)
#>   Blocks      : 4
#>   Replications: 4
#>   Plots       : 16
#>   Seed        : 7
```

``` r

plot_field_layout(d_rcbd, title = "RCBD: Variety Trial")
```

![](02-field-designs_files/figure-html/rcbd-plot-1.png)

``` r

set.seed(2L)
df_rcbd         <- d_rcbd$layout
block_effect    <- as.numeric(df_rcbd$block) * 0.5
trt_effect      <- c(V1 = 0, V2 = 0.8, V3 = 1.5, V4 = 2.2)[df_rcbd$treatment]
df_rcbd$yield   <- 10 + block_effect + trt_effect + rnorm(nrow(df_rcbd), 0, 0.3)

result_rcbd <- analyze_design(d_rcbd, response = "yield", data = df_rcbd)
summary(result_rcbd)
#> agristat ANOVA Summary -- Design: RCBD
#>             Df Sum Sq Mean Sq F value   Pr(>F)    
#> treatment    3 10.214   3.405   21.72 0.000185 ***
#> block        3  4.958   1.653   10.54 0.002652 ** 
#> Residuals    9  1.411   0.157                     
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
```

------------------------------------------------------------------------

## 3. Factorial Design

A factorial design crosses all combinations of two or more factors. All
main effects and interaction terms are estimable.

``` r

d_fact <- design_factorial(
  factor_names  = c("Nitrogen", "Variety"),
  factor_levels = list(
    Nitrogen = c("Low", "High"),
    Variety  = c("V1", "V2", "V3")
  ),
  replicates = 3L,
  seed       = 1L
)
print(d_fact)
#> Field Design: factorial
#>   Treatments  : 6 (High:V2, Low:V1, High:V1, Low:V3, Low:V2, High:V3)
#>   Blocks      : NA
#>   Replications: 3
#>   Plots       : 18
#>   Seed        : 1
cat("Contrast terms:", paste(d_fact$metadata$contrast_coding, collapse = ", "), "\n")
#> Contrast terms: Nitrogen, Variety, Nitrogen * Variety
```

``` r

plot_field_layout(d_fact, title = "2 x 3 Factorial Layout")
```

![](02-field-designs_files/figure-html/factorial-plot-1.png)

``` r

set.seed(3L)
df_fact         <- d_fact$layout
df_fact$yield   <- with(df_fact, {
  mu <- 10
  n  <- ifelse(Nitrogen == "High", 1.2, 0)
  v  <- c(V1 = 0, V2 = 0.5, V3 = 1.0)[Variety]
  mu + n + v + n * v * 0.3 + rnorm(nrow(df_fact), 0, 0.4)
})
result_fact <- analyze_design(d_fact, response = "yield", data = df_fact)
summary(result_fact)
#> agristat ANOVA Summary -- Design: factorial
#>                  Df Sum Sq Mean Sq F value   Pr(>F)    
#> Nitrogen          1  6.987   6.987  76.524 1.49e-06 ***
#> Variety           2  4.633   2.316  25.371 4.89e-05 ***
#> Nitrogen:Variety  2  0.474   0.237   2.598    0.116    
#> Residuals        12  1.096   0.091                     
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
```

------------------------------------------------------------------------

## 4. Split-Plot Design

Split-plot designs arise when it is impractical to randomise all factor
combinations within each block. The whole-plot factor is applied to
large experimental units; the sub-plot factor is applied within each
whole-plot.

``` r

d_sp <- design_split_plot(
  whole_plot_factor = c("Irrigation-On", "Irrigation-Off"),
  sub_plot_factor   = c("V1", "V2", "V3"),
  blocks            = 4L,
  seed              = 99L
)
print(d_sp)
#> Field Design: split_plot
#>   Treatments  : 6 (Irrigation-Off:V2, Irrigation-Off:V3, Irrigation-Off:V1, Irrigation-On:V3, Irrigation-On:V2, Irrigation-On:V1)
#>   Blocks      : 4
#>   Replications: 4
#>   Plots       : 24
#>   Seed        : 99
```

``` r

compute_error_terms(d_sp)
#> whole_plot_error   sub_plot_error 
#>                3               12
```

``` r

set.seed(4L)
df_sp         <- d_sp$layout
df_sp$yield   <- with(df_sp, {
  irr <- ifelse(whole_plot_level == "Irrigation-On", 2, 0)
  var <- c(V1 = 0, V2 = 0.8, V3 = 1.5)[sub_plot_level]
  10 + irr + var + rnorm(nrow(df_sp), 0, 0.5)
})
result_sp <- analyze_design(d_sp, response = "yield", data = df_sp)
#> Registered S3 method overwritten by 'lme4':
#>   method           from
#>   na.action.merMod car
#> boundary (singular) fit: see help('isSingular')
summary(result_sp)
#> agristat ANOVA Summary -- Design: split_plot
#> Linear mixed model fit by REML ['lmerMod']
#> Formula: 
#> yield ~ block + whole_plot_level * sub_plot_level + (1 | whole_plot_id)
#>    Data: data
#> 
#> REML criterion at convergence: 27.7
#> 
#> Scaled residuals: 
#>      Min       1Q   Median       3Q      Max 
#> -1.81075 -0.53903 -0.06656  0.47018  1.54503 
#> 
#> Random effects:
#>  Groups        Name        Variance Std.Dev.
#>  whole_plot_id (Intercept) 0.0000   0.0000  
#>  Residual                  0.1633   0.4041  
#> Number of obs: 24, groups:  whole_plot_id, 8
#> 
#> Fixed effects:
#>                                                Estimate Std. Error t value
#> (Intercept)                                    10.38432    0.24747  41.963
#> block2                                         -0.06041    0.23331  -0.259
#> block3                                         -0.15201    0.23331  -0.652
#> block4                                          0.03598    0.23331   0.154
#> whole_plot_levelIrrigation-On                   1.93008    0.28575   6.754
#> sub_plot_levelV2                                0.56721    0.28575   1.985
#> sub_plot_levelV3                                1.02426    0.28575   3.584
#> whole_plot_levelIrrigation-On:sub_plot_levelV2  0.54686    0.40411   1.353
#> whole_plot_levelIrrigation-On:sub_plot_levelV3  0.51718    0.40411   1.280
#> 
#> Correlation of Fixed Effects:
#>             (Intr) block2 block3 block4 wh__I-O sb__V2 sb__V3 w__I-O:__V2
#> block2      -0.471                                                       
#> block3      -0.471  0.500                                                
#> block4      -0.471  0.500  0.500                                         
#> whl_plt_I-O -0.577  0.000  0.000  0.000                                  
#> sb_plt_lvV2 -0.577  0.000  0.000  0.000  0.500                           
#> sb_plt_lvV3 -0.577  0.000  0.000  0.000  0.500   0.500                   
#> w__I-O:__V2  0.408  0.000  0.000  0.000 -0.707  -0.707 -0.354            
#> w__I-O:__V3  0.408  0.000  0.000  0.000 -0.707  -0.354 -0.707  0.500     
#> optimizer (nloptwrap) convergence code: 0 (OK)
#> boundary (singular) fit: see help('isSingular')
```

The classical table has one error line for each plot size. The
whole-plot factor is tested against the variation between whole plots,
the sub-plot factor and the interaction against the variation within
them:

``` r

anova_table(result_sp)
#>                            Source Df          SS          MS      F value
#> 1                           block  3  0.12161458  0.04053819           NA
#> 2                whole_plot_level  1 31.32064309 31.32064309 2019.2269394
#> 3             Error (whole plots)  3  0.04653362  0.01551121           NA
#> 4                  sub_plot_level  2  6.79451219  3.39725609   16.9647037
#> 5 whole_plot_level:sub_plot_level  2  0.37827280  0.18913640    0.9444807
#> 6               Error (sub-plots) 12  2.40305246  0.20025437           NA
#>        p value
#> 1           NA
#> 2 2.426159e-05
#> 3           NA
#> 4 3.180844e-04
#> 5 4.159765e-01
#> 6           NA
```

------------------------------------------------------------------------

## 5. Latin Square Design

A Latin Square provides two-way blocking, controlling variation in two
orthogonal directions (rows and columns). Each treatment appears exactly
once in each row and each column.

``` r

d_ls <- design_latin_square(
  factor_levels = c("A", "B", "C", "D"),
  seed          = 2024L
)
print(d_ls)
#> Field Design: latin_square
#>   Treatments  : 4 (A, B, C, D)
#>   Blocks      : NA
#>   Replications: 1
#>   Plots       : 16
#>   Seed        : 2024
```

``` r

plot_field_layout(d_ls, title = "4 x 4 Latin Square")
```

![](02-field-designs_files/figure-html/latin-square-plot-1.png)

``` r

set.seed(5L)
df_ls         <- d_ls$layout
df_ls$yield   <- with(df_ls, {
  trt_eff <- c(A = 0, B = 0.5, C = 1.2, D = 2.0)[treatment]
  row_eff <- (as.numeric(row) - 2.5) * 0.3
  col_eff <- (as.numeric(column) - 2.5) * 0.2
  10 + trt_eff + row_eff + col_eff + rnorm(nrow(df_ls), 0, 0.3)
})
result_ls <- analyze_design(d_ls, response = "yield", data = df_ls)
summary(result_ls)
#> agristat ANOVA Summary -- Design: latin_square
#>             Df Sum Sq Mean Sq F value   Pr(>F)    
#> row          3  1.439  0.4795   4.133 0.065887 .  
#> column       3  0.559  0.1863   1.605 0.284186    
#> treatment    3  9.006  3.0020  25.873 0.000786 ***
#> Residuals    6  0.696  0.1160                     
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
```

------------------------------------------------------------------------

## 6. Error Structure Inspection

You can inspect the theoretical error structure of any design with
[`get_error_structure()`](https://lunganlungpg.github.io/agribiostat/reference/get_error_structure.md):

``` r

# Split-plot: two error strata
es_sp <- get_error_structure(d_sp)
str(es_sp)
#> List of 2
#>  $ whole_plot_error:List of 2
#>   ..$ df         : int 3
#>   ..$ description: chr "Error(block:whole_plot_factor)"
#>  $ sub_plot_error  :List of 2
#>   ..$ df         : int 12
#>   ..$ description: chr "Error(whole_plot_id:sub_plot_factor)"
```

------------------------------------------------------------------------

## 7. Strip-Plot and Split-Split-Plot

``` r

d_strip <- design_strip_plot(
  row_factor = c("Herbicide-A", "Herbicide-B", "Herbicide-C"),
  col_factor = c("Low-N", "Mid-N", "High-N"),
  blocks     = 3L,
  seed       = 22L
)
print(d_strip)
#> Field Design: strip_plot
#>   Treatments  : 9 (Herbicide-B:Mid-N, Herbicide-B:High-N, Herbicide-B:Low-N, Herbicide-A:Mid-N, Herbicide-A:High-N, Herbicide-A:Low-N, Herbicide-C:Mid-N, Herbicide-C:High-N, Herbicide-C:Low-N)
#>   Blocks      : 3
#>   Replications: 3
#>   Plots       : 27
#>   Seed        : 22
get_error_structure(d_strip)
#> $row_error
#> $row_error$df
#> [1] 4
#> 
#> $row_error$description
#> [1] "Error for row factor"
#> 
#> 
#> $col_error
#> $col_error$df
#> [1] 4
#> 
#> $col_error$description
#> [1] "Error for column factor"
#> 
#> 
#> $interaction_error
#> $interaction_error$df
#> [1] 8
#> 
#> $interaction_error$description
#> [1] "Error for row x col interaction"
```

``` r

d_ssp <- design_split_split_plot(
  whole_plot_factor   = c("Tillage-Deep", "Tillage-Shallow"),
  sub_plot_factor     = c("Irrigation-On", "Irrigation-Off"),
  sub_sub_plot_factor = c("V1", "V2"),
  blocks              = 3L,
  seed                = 5L
)
print(d_ssp)
#> Field Design: split_split_plot
#>   Treatments  : 8 (Tillage-Shallow:Irrigation-On:V1, Tillage-Shallow:Irrigation-On:V2, Tillage-Shallow:Irrigation-Off:V1, Tillage-Shallow:Irrigation-Off:V2, Tillage-Deep:Irrigation-Off:V1, Tillage-Deep:Irrigation-Off:V2, Tillage-Deep:Irrigation-On:V1, Tillage-Deep:Irrigation-On:V2)
#>   Blocks      : 3
#>   Replications: 3
#>   Plots       : 24
#>   Seed        : 5
names(d_ssp$error_structure)
#> [1] "whole_plot_error"   "sub_plot_error"     "sub_sub_plot_error"
```

------------------------------------------------------------------------

## Summary

| Function | Design | ANOVA model |
|----|----|----|
| [`design_crd()`](https://lunganlungpg.github.io/agribiostat/reference/design_crd.md) | CRD | `aov(y ~ treatment)` |
| [`design_rcbd()`](https://lunganlungpg.github.io/agribiostat/reference/design_rcbd.md) | RCBD | `aov(y ~ treatment + block)` |
| [`design_factorial()`](https://lunganlungpg.github.io/agribiostat/reference/design_factorial.md) | Factorial | `aov(y ~ A * B * ...)` |
| [`design_split_plot()`](https://lunganlungpg.github.io/agribiostat/reference/design_split_plot.md) | Split-plot | `lmer(y ~ block + A * B + (1|wp))` |
| [`design_split_split_plot()`](https://lunganlungpg.github.io/agribiostat/reference/design_split_split_plot.md) | Split-split-plot | `lmer(y ~ block + A * B * C + (1|wp) + (1|wp:B))` |
| [`design_strip_plot()`](https://lunganlungpg.github.io/agribiostat/reference/design_strip_plot.md) | Strip-plot | `lmer(y ~ block + A * B + (1|block:A) + (1|block:B))` |
| [`design_latin_square()`](https://lunganlungpg.github.io/agribiostat/reference/design_latin_square.md) | Latin Square | `aov(y ~ row + column + treatment)` |

All designs use
[`analyze_design()`](https://lunganlungpg.github.io/agribiostat/reference/analyze_design.md)
as a unified dispatcher, and their layouts can be visualised with
[`plot_field_layout()`](https://lunganlungpg.github.io/agribiostat/reference/plot_field_layout.md).
