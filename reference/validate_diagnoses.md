# Validate and Prepare ICD Diagnosis Data

Validates long-format diagnosis data and standardises ICD codes. Removes
missing diagnosis codes and duplicate ID-code combinations.

## Usage

``` r
validate_diagnoses(x, id = "id", code = "code")
```

## Arguments

- x:

  A data frame containing diagnosis records.

- id:

  Name of the identifier column.

- code:

  Name of the ICD diagnosis column.

## Value

A data frame containing two columns: id and code, with standardised
diagnosis codes.

## Examples

``` r
diagnoses <- data.frame(
  patient = c("P001", "P001", "P002"),
  diagnosis = c("i50.0", "I500", "E11.9")
)

validate_diagnoses(
  diagnoses,
  id = "patient",
  code = "diagnosis"
)
#>     id code
#> 1 P001 I500
#> 2 P002 E119
```
