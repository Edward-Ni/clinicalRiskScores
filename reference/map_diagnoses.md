# Map ICD Diagnoses to Clinical Conditions

Matches ICD diagnosis codes to clinical conditions using user-defined
exact or prefix matching rules.

## Usage

``` r
map_diagnoses(x, id = "id", code = "code", mapping)
```

## Arguments

- x:

  A data frame containing long-format ICD diagnoses.

- id:

  Name of the identifier column.

- code:

  Name of the ICD diagnosis column.

- mapping:

  A data frame containing code, condition, and match_type columns.

## Value

A data frame containing id, code, and condition. Each row represents a
matched diagnosis-condition combination. Unmatched diagnoses are
excluded.

## Examples

``` r
diagnoses <- data.frame(
  id = c("P001", "P001", "P002"),
  code = c("I500", "E119", "I501")
)

mapping <- data.frame(
  code = c("I50", "E119"),
  condition = c("heart_failure", "diabetes"),
  match_type = c("prefix", "exact")
)

map_diagnoses(diagnoses, mapping = mapping)
#>     id code     condition
#> 1 P001 I500 heart_failure
#> 2 P002 I501 heart_failure
#> 3 P001 E119      diabetes
```
