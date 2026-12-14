# Calculate Hospital Frailty Risk Score

Calculates the Hospital Frailty Risk Score (HFRS) from ICD-coded
diagnoses using the Gilbert reference weights or user-supplied mapping
and weighting definitions.

## Usage

``` r
score_hfrs(
  x,
  id = "id",
  code = "code",
  mapping = NULL,
  weights = clinicalRiskScores::hfrs_weights
)
```

## Arguments

- x:

  A data frame containing long-format ICD diagnoses.

- id:

  Name of the identifier column.

- code:

  Name of the ICD diagnosis column.

- mapping:

  Optional ICD mapping data frame. If NULL, the Gilbert HFRS mapping is
  used.

- weights:

  A data frame containing icd_code and weight columns. Defaults to the
  bundled Gilbert weights.

## Value

A data frame containing id and the numeric HFRS score.

## Details

Each HFRS diagnosis category contributes its weight at most once per
identifier.

## Examples

``` r
diagnoses <- data.frame(
  id = c("P001", "P001", "P002"),
  code = c("F000", "G810", "F001")
)

score_hfrs(diagnoses)
#>     id HFRS
#> 1 P001 11.5
#> 2 P002  7.1
```
