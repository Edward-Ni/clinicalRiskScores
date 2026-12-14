# Calculate Multiple Clinical Risk Scores

Calculates the Hospital Frailty Risk Score (HFRS), Charlson Comorbidity
Index, and Elixhauser Comorbidity Score from long-format ICD diagnosis
data.

## Usage

``` r
score_all(
  x,
  id = "id",
  code = "code",
  hfrs_mapping = NULL,
  hfrs_weights = clinicalRiskScores::hfrs_weights,
  charlson_map = "charlson_icd10_am",
  charlson_weights = "quan",
  elixhauser_map = "elixhauser_icd10_quan",
  elixhauser_weights = "vw",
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

- hfrs_mapping:

  Optional custom HFRS ICD mapping.

- hfrs_weights:

  HFRS reference weights or custom weights.

- charlson_map:

  Charlson mapping supported by `comorbidity`.

- charlson_weights:

  Charlson weighting method or custom weights.

- elixhauser_map:

  Elixhauser mapping supported by `comorbidity`.

- elixhauser_weights:

  Elixhauser weighting method or custom weights.

- assign0:

  Logical. Whether to apply comorbidity hierarchy rules.

## Value

A data frame containing `id`, `HFRS`, `CHARLSON`, and `ELIXHAUSER`.

## Details

Each scoring method can use independently configured mappings and
weighting methods.

## Examples

``` r
diagnoses <- data.frame(
  id = c("P001", "P001", "P002"),
  code = c("F000", "I500", "E119")
)

score_all(diagnoses)
#>     id HFRS CHARLSON ELIXHAUSER
#> 1 P001  7.1        4          7
#> 2 P002  0.0        0          0
```
