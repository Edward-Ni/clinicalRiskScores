# Validate ICD Diagnosis Mapping

Validates and standardises a user-supplied ICD diagnosis mapping table.
Supports exact and prefix code matching.

## Usage

``` r
validate_mapping(mapping)
```

## Arguments

- mapping:

  A data frame containing ICD mapping definitions.

## Value

A data frame with three columns: code, condition, and match_type.

## Examples

``` r
mapping <- data.frame(
  code = c("I500", "I50", "E119"),
  condition = c("heart_failure", "heart_failure", "diabetes"),
  match_type = c("exact", "prefix", "exact")
)

validate_mapping(mapping)
#>   code     condition match_type
#> 1 I500 heart_failure      exact
#> 2  I50 heart_failure     prefix
#> 3 E119      diabetes      exact
```
