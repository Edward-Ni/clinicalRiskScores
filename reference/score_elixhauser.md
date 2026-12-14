# Calculate Elixhauser Comorbidity Score

Calculates the Elixhauser Comorbidity Score using established or
user-defined scoring weights.

## Usage

``` r
score_elixhauser(
  x,
  id = "id",
  code = "code",
  map = "elixhauser_icd10_quan",
  weights = "vw",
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

  Elixhauser ICD mapping supported by comorbidity.

- weights:

  Either "vw", "swiss", NULL for an unweighted score, or a data frame
  containing condition and weight columns.

- assign0:

  Logical. Whether to apply comorbidity hierarchy rules. Defaults to
  TRUE.

## Value

A data frame containing id and numeric ELIXHAUSER.

## Details

Supports van Walraven (2009), Swiss (2021), unweighted, and custom
weighting methods.

## Examples

``` r
diagnoses <- data.frame(
  id = c("P001", "P001", "P002"),
  code = c("I500", "E119", "J440")
)

score_elixhauser(diagnoses)
#>     id ELIXHAUSER
#> 1 P001          7
#> 2 P002          3
```
