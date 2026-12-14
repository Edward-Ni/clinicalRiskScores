# Calculate Charlson Comorbidity Index

Calculates the Charlson Comorbidity Index (CCI) using established or
user-defined scoring weights.

## Usage

``` r
score_charlson(
  x,
  id = "id",
  code = "code",
  map = "charlson_icd10_am",
  weights = "quan",
  assign0 = TRUE
)
```

## Arguments

- x:

  A data frame containing long-format ICD diagnoses.

- id:

  Name of the identifier column.

- code:

  Name of the ICD diagnosis column.

- map:

  Charlson ICD mapping supported by comorbidity.

- weights:

  Either "quan", "charlson", NULL for an unweighted score, or a data
  frame containing condition and weight columns.

- assign0:

  Logical. Whether to apply Charlson hierarchy rules. Defaults to TRUE.

## Value

A data frame containing id and numeric CHARLSON.

## Details

Supports the original Charlson weights (1987), revised Quan weights
(2011), and custom condition weights.

## Examples

``` r
diagnoses <- data.frame(
  id = c("P001", "P001", "P002"),
  code = c("E100", "E102", "I500")
)

score_charlson(diagnoses)
#>     id CHARLSON
#> 1 P001        1
#> 2 P002        2
```
