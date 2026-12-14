# Validate Clinical Scoring Weights

Validates and standardises a user-supplied weighting table for
calculating clinical risk and comorbidity scores.

## Usage

``` r
validate_weights(weights)
```

## Arguments

- weights:

  A data frame containing condition and weight columns.

## Value

A data frame containing validated condition and numeric weight columns.

## Details

Supports positive, negative, and zero weights.

## Examples

``` r
weights <- data.frame(
  condition = c("heart_failure", "diabetes", "renal_disease"),
  weight = c(2, 1, 3)
)

validate_weights(weights)
#>       condition weight
#> 1 heart_failure      2
#> 2      diabetes      1
#> 3 renal_disease      3
```
