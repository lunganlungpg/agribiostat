# Module 1: Data Ingestion & Pre-Processing

``` r

library(agristat)
```

## Overview

Module 1 provides the complete data ingestion and pre-processing
workflow for agricultural field trials. The workflow consists of five
steps:

1.  **Import** field data from CSV, Excel, or spatial formats
2.  **Declare** null and alternative hypotheses
3.  **Check** statistical assumptions (normality, variance homogeneity)
4.  **Transform** data if assumptions are violated
5.  **Report** findings with plain-language recommendations

------------------------------------------------------------------------

## Step 1 — Import field data

``` r

# Create a small example dataset
tmp <- tempfile(fileext = ".csv")
write.csv(
  data.frame(
    plot      = 1:12,
    yield     = c(3.2, 4.1, 3.8, 4.5, 2.9, 3.6,
                  4.0, 3.7, 3.5, 4.2, 3.1, 4.4),
    treatment = rep(c("A", "B", "C"), times = 4)
  ),
  tmp,
  row.names = FALSE
)

field_data <- import_field_data(tmp)
print(field_data)
#> # A tibble: 12 × 3
#>     plot yield treatment
#>    <dbl> <dbl> <chr>    
#>  1     1   3.2 A        
#>  2     2   4.1 B        
#>  3     3   3.8 C        
#>  4     4   4.5 A        
#>  5     5   2.9 B        
#>  6     6   3.6 C        
#>  7     7   4   A        
#>  8     8   3.7 B        
#>  9     9   3.5 C        
#> 10    10   4.2 A        
#> 11    11   3.1 B        
#> 12    12   4.4 C
attr(field_data, "agristat_metadata")
#>              column      type n_missing
#> plot           plot   numeric         0
#> yield         yield   numeric         0
#> treatment treatment character         0
```

------------------------------------------------------------------------

## Step 2 — Declare a hypothesis

``` r

h <- declare_hypothesis(
  h0    = "No significant difference in yield between treatments A, B, and C",
  h1    = "At least one treatment produces a significantly different yield",
  alpha = 0.05
)
print(h)
#> Hypothesis
#> ----------------------------------------
#> H₀: No significant difference in yield between treatments A, B, and C
#> H₁: At least one treatment produces a significantly different yield
#> Significance level (α = 0.05)
```

------------------------------------------------------------------------

## Step 3 — Check statistical assumptions

``` r

report <- check_assumptions(
  x      = field_data$yield,
  groups = field_data$treatment,
  alpha  = h$alpha
)
print(report)
#> Assumption Report
#> ----------------------------------------
#> Significance level: α = 0.05
#> 
#> Normality of the deviations from the group means
#> 
#> Test Results:
#>   Shapiro-Wilk         stat = 0.960  p = 0.7825  [PASS]
#>   Levene               stat = 0.354  p = 0.7116  [PASS]
#> 
#> Recommendation:
#>   Assumptions appear to be met. Proceed with standard parametric
#>   analysis.
```

The analysis of variance needs normal *errors*, not normal yields. With
`groups`, the Shapiro-Wilk test therefore uses the deviations from the
treatment means. For a trial with blocks, give the fitted model instead:
`check_assumptions(analyze_design(...))`.

------------------------------------------------------------------------

## Step 4 — Apply a transformation if needed

If the normality or variance homogeneity assumption is violated, use
[`auto_transform()`](https://lunganlungpg.github.io/agribiostat/reference/auto_transform.md)
to identify the best data transformation:

``` r

# Simulate skewed data for demonstration
set.seed(42)
skewed <- exp(rnorm(30, mean = 1.5, sd = 0.5))

tr_result <- auto_transform(skewed, response_name = "yield")
print(tr_result)
#> Auto-Transform Result
#> ----------------------------------------
#> Best transformation: boxcox
#> Original SW p-value: 0.0099
#> Transformed SW p-value: 0.4935
#> Box-Cox lambda: 0.1966
#> Formula suggestion: I((yield^0.197 - 1) / 0.197) ~ treatment
```

The plot comparing the original and transformed distributions:

``` r

tr_result$plot
```

![](01-data-ingestion_files/figure-html/transform-plot-1.png)

------------------------------------------------------------------------

## Step 5 — Get non-parametric recommendations

If parametric assumptions cannot be met even after transformation:

``` r

recs <- suggest_nonparametric(report, n_groups = 3L)
cat(recs, sep = "\n")
#> All assumptions met at α = 0.05. Proceed with standard parametric analysis.
```

------------------------------------------------------------------------

## Mendelian Segregation Test

For genetics applications, test whether observed offspring ratios match
expected Mendelian ratios:

``` r

# 3:1 monohybrid cross (dominant:recessive)
seg <- chi_square_segregation(
  observed        = c(75, 25),
  expected_ratios = c(3, 1)
)
print(seg)
#> Chi-Square Segregation Test
#> ----------------------------------------
#> Expected ratio: 3:1
#> Observed:  75, 25
#> Expected:  75, 25
#> χ²(1) = 0.000,  p = 1.0000
#> 
#> Data are consistent with a 3:1 ratio at α = 0.05 (p = 1.0000).

# 9:3:3:1 dihybrid cross
seg2 <- chi_square_segregation(
  observed        = c(90, 30, 30, 10),
  expected_ratios = c(9, 3, 3, 1)
)
print(seg2)
#> Chi-Square Segregation Test
#> ----------------------------------------
#> Expected ratio: 9:3:3:1
#> Observed:  90, 30, 30, 10
#> Expected:  90, 30, 30, 10
#> χ²(3) = 0.000,  p = 1.0000
#> 
#> Data are consistent with a 9:3:3:1 ratio at α = 0.05 (p = 1.0000).
```

------------------------------------------------------------------------

## Session Info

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
#>  [1] utf8_1.2.6         sass_0.5.0         generics_0.1.4     hms_1.1.4         
#>  [5] digest_0.6.39      magrittr_2.0.5     evaluate_1.0.5     grid_4.6.2        
#>  [9] RColorBrewer_1.1-3 fastmap_1.2.0      jsonlite_2.1.0     Formula_1.2-6     
#> [13] scales_1.4.0       textshaping_1.1.0  jquerylib_0.1.4    abind_1.4-8       
#> [17] cli_3.6.6          rlang_1.3.0        crayon_1.5.3       bit64_4.8.6       
#> [21] withr_3.0.3        cachem_1.1.0       yaml_2.3.12        otel_0.3.0        
#> [25] tools_4.6.2        parallel_4.6.2     tzdb_0.5.0         dplyr_1.2.1       
#> [29] ggplot2_4.0.5      vctrs_0.7.4        R6_2.6.1           lifecycle_1.0.5   
#> [33] fs_2.1.0           car_3.1-5          htmlwidgets_1.6.4  bit_4.6.0         
#> [37] vroom_1.7.1        ragg_1.6.0         pkgconfig_2.0.3    desc_1.4.3        
#> [41] pkgdown_2.2.1      pillar_1.11.1      bslib_0.12.0       gtable_0.3.6      
#> [45] glue_1.8.1         systemfonts_1.3.6  xfun_0.64          tibble_3.3.1      
#> [49] tidyselect_1.2.1   knitr_1.53         farver_2.1.2       htmltools_0.5.9   
#> [53] labeling_0.4.3     rmarkdown_2.33     carData_3.0-6      readr_2.2.0       
#> [57] compiler_4.6.2     S7_1.0.1
```
