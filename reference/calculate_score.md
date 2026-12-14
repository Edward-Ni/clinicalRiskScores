# Calculate Weighted Clinical Risk Scores

Calculates weighted scores from a binary clinical condition matrix using
user-supplied condition weights.

## Usage

``` r
calculate_score(x, weights, id = "id", score_name = "score")
```

## Arguments

- x:

  A data frame containing an identifier column and binary condition
  indicators.

- weights:

  A data frame containing condition and weight columns.

- id:

  Name of the identifier column. Defaults to "id".

- score_name:

  Name of the output score column. Defaults to "score".

## Value

A data frame containing the identifier and calculated numeric score.

## Details

Each score is calculated as the sum of condition indicators multiplied
by their corresponding weights.

## Examples

``` r
x <- data.frame(
  id = c("P001", "P002", "P003"),
  heart_failure = c(1L, 1L, 0L),
  diabetes = c(1L, 0L, 0L)
)

weights <- data.frame(
  condition = c("heart_failure", "diabetes"),
  weight = c(2, 1)
)

calculate_score(x, weights)
#>     id score
#> 1 P001     3
#> 2 P002     2
#> 3 P003     0
```
