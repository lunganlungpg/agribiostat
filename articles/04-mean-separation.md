# 04 — Mean Separation & Post-Hoc Tests

``` r

library(agristat)
```

## Introduction

After a significant ANOVA F-test, the practitioner needs to determine
*which* treatment means differ. This is the **mean separation** or
**post-hoc testing** step. The `agristat` package provides four methods:

| Method | Function | Error-rate control |
|----|----|----|
| Duncan’s MRT | [`dmrt()`](https://lunganlungpg.github.io/agribiostat/reference/dmrt.md) | Experimentwise |
| Tukey’s HSD | [`tukey_hsd()`](https://lunganlungpg.github.io/agribiostat/reference/tukey_hsd.md) | Family-wise (FWER) |
| Dunnett’s test | [`dunnett_test()`](https://lunganlungpg.github.io/agribiostat/reference/dunnett_test.md) | Family-wise vs control |
| Orthogonal contrasts | [`test_contrasts()`](https://lunganlungpg.github.io/agribiostat/reference/test_contrasts.md) | Per-contrast |

The unified dispatcher
[`mean_separation()`](https://lunganlungpg.github.io/agribiostat/reference/mean_separation.md)
routes to the appropriate function automatically.

------------------------------------------------------------------------

## Example Dataset

We use a simple one-way ANOVA with four rice varieties:

``` r

set.seed(2024)
dat <- data.frame(
  yield = c(
    rnorm(5, mean = 4.2, sd = 0.3),   # Variety A
    rnorm(5, mean = 3.8, sd = 0.3),   # Variety B
    rnorm(5, mean = 5.1, sd = 0.3),   # Variety C
    rnorm(5, mean = 4.5, sd = 0.3)    # Variety D
  ),
  variety = factor(rep(c("A", "B", "C", "D"), each = 5))
)

fit <- aov(yield ~ variety, data = dat)
summary(fit)
#>             Df Sum Sq Mean Sq F value  Pr(>F)   
#> variety      3  3.264   1.088    8.57 0.00127 **
#> Residuals   16  2.031   0.127                   
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
```

The ANOVA is significant. We can now proceed to mean separation.

------------------------------------------------------------------------

## 1. Duncan’s Multiple Range Test (DMRT)

DMRT is widely used in agricultural journals. It maximises power (most
liberal) and is best for exploratory experiments.

``` r

res_dmrt <- mean_separation(fit, method = "dmrt")
print(res_dmrt)
#> Mean Separation: DMRT
#> ---------------------------------------------
#> Means with significance letters:
#>  treatment     mean letters
#>          C 4.898875       a
#>          A 4.337276       b
#>          D 4.245515       b
#>          B 3.761224       c
#> 
#> Recommendation: DMRT: maximises power; best for exploratory experiments. More liberal than Tukey.
```

### Direct call

``` r

cell_means <- tapply(dat$yield, dat$variety, mean)
aov_sum    <- summary(fit)[[1]]
mse        <- aov_sum["Residuals", "Mean Sq"]
df_res     <- aov_sum["Residuals", "Df"]

dmrt_res <- dmrt(
  means = cell_means,
  mse   = mse,
  df    = df_res,
  alpha = 0.05,
  n     = 5
)
print(dmrt_res)
#> Duncan's Multiple Range Test
#> ----------------------------------------
#> MSE = 0.1270, df = 16, alpha = 0.050
#> Harmonic mean of replications: 5.00
#> 
#> Treatment Means (sorted):
#>  treatment     mean letters
#>          C 4.898875       a
#>          A 4.337276       b
#>          D 4.245515       b
#>          B 3.761224       c
#> 
#> Critical Ranges:
#>     R2     R3     R4 
#> 0.4777 0.5009 0.5155
```

### Visualisation

``` r

plot_means(res_dmrt, y_label = "Grain Yield (t/ha)", mse = mse, n_rep = 5)
```

![Treatment means with DMRT
letters](04-mean-separation_files/figure-html/plot-dmrt-1.png)

Treatment means with DMRT letters

------------------------------------------------------------------------

## 2. Tukey’s Honestly Significant Difference (HSD)

Tukey’s HSD controls the family-wise error rate at $`\alpha`$ for *all*
pairwise comparisons simultaneously. Recommended for confirmatory
studies.

``` r

res_tukey <- mean_separation(fit, method = "tukey")
print(res_tukey)
#> Mean Separation: TUKEY
#> ---------------------------------------------
#> Means with significance letters:
#>  treatment     mean letters
#>          C 4.898875       a
#>          A 4.337276       a
#>          D 4.245515       b
#>          B 3.761224       b
#> 
#> Recommendation: Tukey HSD: controls FWER; recommended for confirmatory experiments with all pairwise comparisons.
```

### Interval plot

``` r

plot_tukey(res_tukey$results)
```

![Tukey HSD pairwise confidence
intervals](04-mean-separation_files/figure-html/plot-tukey-1.png)

Tukey HSD pairwise confidence intervals

------------------------------------------------------------------------

## 3. Comparing DMRT vs Tukey

``` r

cat("DMRT letters:\n")
#> DMRT letters:
print(res_dmrt$means_with_letters[, c("treatment", "mean", "letters")])
#>   treatment     mean letters
#> 1         C 4.898875       a
#> 2         A 4.337276       b
#> 3         D 4.245515       b
#> 4         B 3.761224       c

cat("\nTukey letters:\n")
#> 
#> Tukey letters:
print(res_tukey$means_with_letters[, c("treatment", "mean", "letters")])
#>   treatment     mean letters
#> 1         C 4.898875       a
#> 2         A 4.337276       a
#> 3         D 4.245515       b
#> 4         B 3.761224       b
```

DMRT typically produces more significant differences (more groups) than
Tukey’s HSD because it uses a lower critical value for small spans.

------------------------------------------------------------------------

## 4. Dunnett’s Test (Treatment vs Control)

When the objective is only to compare each treatment against a **control
group**, Dunnett’s test provides greater power than pairwise tests.

``` r

set.seed(2024)
dat2 <- data.frame(
  response = c(
    rnorm(6, mean = 10.0, sd = 1.0),   # control
    rnorm(6, mean = 12.5, sd = 1.0),   # drug A
    rnorm(6, mean = 10.3, sd = 1.0)    # drug B
  ),
  group = factor(rep(c("control", "drugA", "drugB"), each = 6))
)
fit2 <- aov(response ~ group, data = dat2)
```

``` r

res_dunnett <- mean_separation(fit2, method = "dunnett",
                               control_group = "control")
print(res_dunnett)
#> Mean Separation: DUNNETT
#> ---------------------------------------------
#> Means with significance letters:
#>  treatment      mean letters
#>      drugA 11.976396    <NA>
#>    control 10.596715    <NA>
#>      drugB  9.837848    <NA>
#> 
#> Recommendation: Dunnett: optimal when comparing treatments only to a control; more powerful than Tukey for this restricted set.
```

Alternatively, call
[`dunnett_test()`](https://lunganlungpg.github.io/agribiostat/reference/dunnett_test.md)
directly:

``` r

d_res <- dunnett_test(
  response  = dat2$response,
  group     = dat2$group,
  control   = "control",
  alpha     = 0.05,
  alternative = "two.sided"
)
print(d_res)
#> Dunnett's Test
#> ----------------------------------------
#> Control: 'control', alpha = 0.050, alternative: two.sided
#> 
#> Comparisons vs Control:
#>  treatment estimate     se t_stat p_value
#>      drugA   1.3797 0.6299  2.190  0.0798
#>      drugB  -0.7589 0.6299 -1.205  0.3982
#> 
#> Significant vs control:
#> drugA drugB 
#> FALSE FALSE
```

------------------------------------------------------------------------

## 5. Orthogonal Contrasts

Orthogonal contrasts partition the treatment SS into interpretable
single-degree-of-freedom components. They are best for **planned**,
hypothesis-driven comparisons.

``` r

set.seed(2024)
dat3 <- data.frame(
  yield = c(
    rnorm(4, mean = 10, sd = 1),   # A: low N
    rnorm(4, mean = 12, sd = 1),   # B: medium N
    rnorm(4, mean = 14, sd = 1),   # C: high N
    rnorm(4, mean = 11, sd = 1)    # D: high N + micronutrient
  ),
  trt = factor(rep(c("A", "B", "C", "D"), each = 4))
)
fit3 <- aov(yield ~ trt, data = dat3)
```

Define a set of **orthogonal** contrasts:

``` r

# Contrasts (rows must sum to 0; inner products must equal 0)
cmat <- rbind(
  "Low vs High N"    = c( 1,  1, -1, -1) / 2,
  "A vs B"           = c( 1, -1,  0,  0),
  "C vs D"           = c( 0,  0,  1, -1)
)

validate_contrasts(cmat)  # Should return TRUE
#> [1] TRUE

res_contr <- mean_separation(fit3, method = "contrasts",
                              contrast_matrix = cmat)
print(res_contr)
#> Mean Separation: CONTRASTS
#> ---------------------------------------------
#> Means with significance letters:
#>  treatment     mean letters
#>          C 13.11269    <NA>
#>          B 12.71452    <NA>
#>          D 10.42570    <NA>
#>          A 10.28246    <NA>
#> 
#> Recommendation: Orthogonal contrasts: for planned, hypothesis-driven comparisons. Partitions treatment SS into interpretable components.
format_contrast_output(res_contr$results)
#> 
#> Orthogonal Contrasts
#> ---------------------------------------------------------------
#> Contrast                     SS   df          F    p-value  Sig
#> ---------------------------------------------------------------
#> Low vs High N            0.2931    1     0.2342     0.6371     
#> A vs B                  11.8298    1     9.4520     0.0096    *
#> C vs D                  14.4398    1    11.5374     0.0053    *
#> ---------------------------------------------------------------
#> Orthogonal: TRUE
```

------------------------------------------------------------------------

## 6. Choosing the Right Test

    Is there a designated control group?
    ├─ YES → Use dunnett_test()  (most powerful for this case)
    └─ NO
       ├─ Were comparisons planned before collecting data?
       │  ├─ YES → Use test_contrasts()  (greatest power for specific hypotheses)
       │  └─ NO (all pairwise)
       │     ├─ Confirmatory / publication with FWER control → tukey_hsd()
       │     └─ Exploratory / maximum power                  → dmrt()

------------------------------------------------------------------------

## 7. Unequal Replication

Both
[`dmrt()`](https://lunganlungpg.github.io/agribiostat/reference/dmrt.md)
and
[`tukey_hsd()`](https://lunganlungpg.github.io/agribiostat/reference/tukey_hsd.md)
handle unequal replication via the harmonic mean approach:

``` r

set.seed(7)
dat_unequal <- data.frame(
  yield = c(rnorm(3, 10), rnorm(5, 12), rnorm(4, 11)),
  trt   = factor(c(rep("A", 3), rep("B", 5), rep("C", 4)))
)
fit_uneq <- aov(yield ~ trt, data = dat_unequal)
res_uneq  <- mean_separation(fit_uneq, method = "dmrt")
print(res_uneq$means_with_letters)
#>   treatment     mean letters
#> 1         C 12.35409       a
#> 2         B 11.66019       a
#> 3         A 10.13206       b
```

------------------------------------------------------------------------

## Session info

``` r

sessionInfo()
#> R version 4.6.2 (2026-10-29)
#> Platform: x86_64-pc-linux-gnu
#> Running under: Ubuntu 26.04.1 LTS
#> 
#> Matrix products: default
#> BLAS:   /usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3 
#> LAPACK: /usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.32.so;  LAPACK version 3.12.0
#> 
#> locale:
#>  [1] LC_CTYPE=C.UTF-8       LC_NUMERIC=C           LC_TIME=C.UTF-8       
#>  [4] LC_COLLATE=C.UTF-8     LC_MONETARY=C.UTF-8    LC_MESSAGES=C.UTF-8   
#>  [7] LC_PAPER=C.UTF-8       LC_NAME=C              LC_ADDRESS=C          
#> [10] LC_TELEPHONE=C         LC_MEASUREMENT=C.UTF-8 LC_IDENTIFICATION=C   
#> 
#> time zone: UTC
#> tzcode source: system (glibc)
#> 
#> attached base packages:
#> [1] stats     graphics  grDevices utils     datasets  methods   base     
#> 
#> other attached packages:
#> [1] agristat_1.0.1
#> 
#> loaded via a namespace (and not attached):
#>  [1] gtable_0.3.6       jsonlite_2.0.0     dplyr_1.2.1        compiler_4.6.2    
#>  [5] tidyselect_1.2.1   jquerylib_0.1.4    systemfonts_1.3.6  scales_1.4.0      
#>  [9] textshaping_1.1.0  yaml_2.3.12        fastmap_1.2.0      readr_2.2.0       
#> [13] ggplot2_4.0.5      R6_2.6.1           labeling_0.4.3     generics_0.1.4    
#> [17] Formula_1.2-6      knitr_1.52         htmlwidgets_1.6.4  tibble_3.3.1      
#> [21] car_3.1-5          desc_1.4.3         tzdb_0.5.0         bslib_0.12.0      
#> [25] pillar_1.11.1      RColorBrewer_1.1-3 rlang_1.3.0        cachem_1.1.0      
#> [29] xfun_0.63          fs_2.1.0           sass_0.5.0         S7_1.0.1          
#> [33] otel_0.3.0         cli_3.6.6          withr_3.0.3        pkgdown_2.2.1     
#> [37] magrittr_2.0.5     digest_0.6.39      grid_4.6.2         mvtnorm_1.5-0     
#> [41] hms_1.1.4          lifecycle_1.0.5    vctrs_0.7.4        evaluate_1.0.5    
#> [45] glue_1.8.1         farver_2.1.2       ragg_1.6.0         abind_1.4-8       
#> [49] carData_3.0-6      rmarkdown_2.32     pkgconfig_2.0.3    tools_4.6.2       
#> [53] htmltools_0.5.9
```
