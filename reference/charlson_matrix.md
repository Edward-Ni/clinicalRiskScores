# Create Charlson Comorbidity Indicator Matrix

Generates binary Charlson comorbidity indicators using the established
mappings from the comorbidity package.

## Usage

``` r
charlson_matrix(
  x,
  id = "id",
  code = "code",
  map = "charlson_icd10_am",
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

  Charlson mapping supported by comorbidity. Defaults to
  "charlson_icd10_am".

- assign0:

  Logical. Whether to apply Charlson comorbidity hierarchy rules.
  Defaults to TRUE.

## Value

A data frame containing id and binary Charlson comorbidity indicators.

## Details

By default, the Australian ICD-10 modification is used, with Charlson
hierarchy rules applied.

## Examples

``` r
diagnoses <- data.frame(
  id = c("P001", "P001", "P002"),
  code = c("I500", "E119", "J440")
)

charlson_matrix(diagnoses)
#>     id mi chf pvd cevd dementia cpd rheumd pud mld diab diabwc hp rend canc
#> 1 P001  0   1   0    0        0   0      0   0   0    1      0  0    0    0
#> 2 P002  0   0   0    0        0   1      0   0   0    0      0  0    0    0
#>   msld metacanc aids
#> 1    0        0    0
#> 2    0        0    0
```
