# Categorise Hospital Frailty Risk Scores

Classifies numerical Hospital Frailty Risk Scores (HFRS) into low,
intermediate, and high frailty risk categories.

## Usage

``` r
hfrs_categories(score)
```

## Arguments

- score:

  A numeric vector of HFRS scores.

## Value

An ordered factor with levels low, intermediate, and high.

## Details

Categories are defined as:

- Low: HFRS \< 5

- Intermediate: HFRS \>= 5 and \<= 15

- High: HFRS \> 15

Missing scores remain missing.

## Examples

``` r
hfrs_categories(c(0, 4.9, 5, 10, 15, 15.1, NA))
#> [1] low          low          intermediate intermediate intermediate
#> [6] high         <NA>        
#> Levels: low < intermediate < high
```
