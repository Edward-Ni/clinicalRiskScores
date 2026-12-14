# Create Binary Clinical Condition Matrix

Converts long-format diagnosis-condition matches into binary condition
indicators, with one row per identifier.

## Usage

``` r
condition_matrix(x, ids, conditions = NULL)
```

## Arguments

- x:

  A data frame containing id and condition columns, typically produced
  by
  [`map_diagnoses()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/map_diagnoses.md).

- ids:

  A vector containing all identifiers to include.

- conditions:

  Optional character vector of condition names. If NULL, conditions are
  derived from x.

## Value

A data frame containing id and one binary integer column for each
condition.

## Details

Each condition is counted at most once per identifier. Identifiers
without matching conditions receive zero indicators.

## Examples

``` r
matches <- data.frame(
  id = c("P001", "P001", "P002"),
  condition = c("heart_failure", "diabetes", "diabetes")
)

condition_matrix(
  x = matches,
  ids = c("P001", "P002", "P003")
)
#>     id heart_failure diabetes
#> 1 P001             1        1
#> 2 P002             0        1
#> 3 P003             0        0
```
