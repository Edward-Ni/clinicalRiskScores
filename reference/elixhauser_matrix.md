# Create Elixhauser Comorbidity Indicator Matrix

Generates binary Elixhauser comorbidity indicators using established ICD
mappings from the comorbidity package.

## Usage

``` r
elixhauser_matrix(
  x,
  id = "id",
  code = "code",
  map = "elixhauser_icd10_quan",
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

  Elixhauser mapping supported by comorbidity. Defaults to
  "elixhauser_icd10_quan".

- assign0:

  Logical. Whether to apply comorbidity hierarchy rules. Defaults to
  TRUE.

## Value

A data frame containing id and 31 binary Elixhauser comorbidity
indicators.

## Details

By default, the Quan ICD-10 mapping is used, with comorbidity hierarchy
rules applied.

## Examples

``` r
diagnoses <- data.frame(
  id = c("P001", "P001", "P002"),
  code = c("I500", "E119", "J440")
)

elixhauser_matrix(diagnoses)
#>     id chf carit valv pcd pvd hypunc hypc para ond cpd diabunc diabc hypothy rf
#> 1 P001   1     0    0   0   0      0    0    0   0   0       1     0       0  0
#> 2 P002   0     0    0   0   0      0    0    0   0   1       0     0       0  0
#>   ld pud aids lymph metacanc solidtum rheumd coag obes wloss fed blane dane
#> 1  0   0    0     0        0        0      0    0    0     0   0     0    0
#> 2  0   0    0     0        0        0      0    0    0     0   0     0    0
#>   alcohol drug psycho depre
#> 1       0    0      0     0
#> 2       0    0      0     0
```
