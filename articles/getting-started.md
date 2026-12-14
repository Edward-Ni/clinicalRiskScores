# Getting Started with clinicalRiskScores

## Introduction

`clinicalRiskScores` is an R package for calculating clinical risk and
comorbidity scores from ICD-coded diagnosis data.

The package currently supports:

1.  Hospital Frailty Risk Score (HFRS)
2.  Charlson Comorbidity Index (CCI)
3.  Elixhauser Comorbidity Score (ECI)

The package also supports custom ICD mappings and scoring weights.

## Load the package

``` r

library(clinicalRiskScores)
```

## Prepare diagnosis data

The package accepts long-format diagnosis data containing an identifier
and an ICD diagnosis code.

Each individual may have multiple diagnosis records.

``` r

diagnoses <- data.frame(
  id = c(
    "P001", "P001", "P001",
    "P002", "P002",
    "P003", "P004"
  ),
  code = c(
    "F000", "I500", "E119",
    "G810", "J440",
    "E102", NA_character_
  )
)

diagnoses
#>     id code
#> 1 P001 F000
#> 2 P001 I500
#> 3 P001 E119
#> 4 P002 G810
#> 5 P002 J440
#> 6 P003 E102
#> 7 P004 <NA>
```

The example data are synthetic.

The identifier can represent a patient, hospitalisation, episode, or
another unit of analysis.

## Validate diagnosis data

Before calculating scores, diagnosis codes can be standardised and
validated.

``` r

validated <- validate_diagnoses(
  x = diagnoses,
  id = "id",
  code = "code"
)

validated
#>     id code
#> 1 P001 F000
#> 2 P001 I500
#> 3 P001 E119
#> 4 P002 G810
#> 5 P002 J440
#> 6 P003 E102
```

The function:

- Converts ICD codes to uppercase.
- Removes decimal points.
- Removes missing diagnosis codes.
- Removes duplicate ID-code combinations.

## Hospital Frailty Risk Score

The Hospital Frailty Risk Score uses ICD diagnosis categories and
associated weights.

### Calculate HFRS

``` r

hfrs <- score_hfrs(diagnoses)

hfrs
#>     id HFRS
#> 1 P001  7.1
#> 2 P002  4.4
#> 3 P003  0.0
#> 4 P004  0.0
```

By default, the package uses the bundled Gilbert HFRS weights.

Each three-character ICD category contributes its weight at most once
per identifier.

### Generate HFRS indicators

``` r

hfrs_indicators <- hfrs_matrix(diagnoses)

hfrs_indicators[
  ,
  c("id", "F00", "G81", "G30"),
  drop = FALSE
]
#>     id F00 G81 G30
#> 1 P001   1   0   0
#> 2 P002   0   1   0
#> 3 P003   0   0   0
#> 4 P004   0   0   0
```

Each indicator is binary:

- `1`: The ICD category was identified.
- `0`: The ICD category was not identified.

### Categorise HFRS

``` r

hfrs$HFRS_CATEGORY <- hfrs_categories(hfrs$HFRS)

hfrs
#>     id HFRS HFRS_CATEGORY
#> 1 P001  7.1  intermediate
#> 2 P002  4.4           low
#> 3 P003  0.0           low
#> 4 P004  0.0           low
```

The commonly used HFRS categories are:

| Category     | HFRS    |
|--------------|---------|
| Low          | \< 5    |
| Intermediate | 5 to 15 |
| High         | \> 15   |

## Charlson Comorbidity Index

The Charlson Comorbidity Index identifies 17 comorbidity conditions.

### Calculate Charlson scores

``` r

charlson <- score_charlson(
  x = diagnoses,
  map = "charlson_icd10_am",
  weights = "quan",
  assign0 = TRUE
)

charlson
#>     id CHARLSON
#> 1 P001        4
#> 2 P002        3
#> 3 P003        1
#> 4 P004        0
```

The example uses the Australian ICD-10 modification and Quan’s revised
weighting system.

### Generate Charlson indicators

``` r

charlson_indicators <- charlson_matrix(
  x = diagnoses,
  map = "charlson_icd10_am"
)

charlson_indicators[
  ,
  c("id", "chf", "diab", "diabwc"),
  drop = FALSE
]
#>     id chf diab diabwc
#> 1 P001   1    1      0
#> 2 P002   0    0      0
#> 3 P003   0    0      1
#> 4 P004   0    0      0
```

Setting `assign0 = TRUE` applies relevant comorbidity hierarchy rules.

## Elixhauser Comorbidity Score

The Elixhauser classification identifies 31 comorbidity conditions.

### Calculate Elixhauser scores

``` r

elixhauser <- score_elixhauser(
  x = diagnoses,
  map = "elixhauser_icd10_quan",
  weights = "vw",
  assign0 = TRUE
)

elixhauser
#>     id ELIXHAUSER
#> 1 P001          7
#> 2 P002         10
#> 3 P003          0
#> 4 P004          0
```

The example uses van Walraven weights.

Unlike HFRS, some Elixhauser weighting methods allow negative scores.

### Generate Elixhauser indicators

``` r

elixhauser_indicators <- elixhauser_matrix(diagnoses)

elixhauser_indicators[
  ,
  c("id", "chf", "diabunc", "diabc"),
  drop = FALSE
]
#>     id chf diabunc diabc
#> 1 P001   1       1     0
#> 2 P002   0       0     0
#> 3 P003   0       0     1
#> 4 P004   0       0     0
```

## Calculate all three scores

The
[`score_all()`](https://Edward-Ni.github.io/clinicalRiskScores/reference/score_all.md)
function calculates HFRS, Charlson, and Elixhauser scores together.

``` r

results <- score_all(diagnoses)

results
#>     id HFRS CHARLSON ELIXHAUSER
#> 1 P001  7.1        4          7
#> 2 P002  4.4        3         10
#> 3 P003  0.0        1          0
#> 4 P004  0.0        0          0
```

The output contains:

- `id`
- `HFRS`
- `CHARLSON`
- `ELIXHAUSER`

Each identifier appears once.

Individuals without valid diagnoses receive zero scores.

## Customise scoring methods

Each scoring method can use different mappings and weights.

``` r

custom_results <- score_all(
  x = diagnoses,
  charlson_map = "charlson_icd10_quan",
  charlson_weights = "charlson",
  elixhauser_weights = "swiss"
)

custom_results
#>     id HFRS CHARLSON ELIXHAUSER
#> 1 P001  7.1        3         14
#> 2 P002  4.4        3         14
#> 3 P003  0.0        2         -1
#> 4 P004  0.0        0          0
```

For fully user-defined mappings and weights, see the separate
customisation tutorials.

## Reference data

The package includes the Gilbert HFRS weights.

``` r

data("hfrs_weights", package = "clinicalRiskScores")

head(hfrs_weights)
#>   icd_code
#> 1      F00
#> 2      G81
#> 3      G30
#> 4      I69
#> 5      R29
#> 6      N39
#>                                                                                              icd_desc
#> 1                                                                     Dementia in Alzheimer's disease
#> 2                                                                                          Hemiplegia
#> 3                                                                                 Alzheimer's disease
#> 4                                               Sequelae of cerebrovascular disease (secondary codes)
#> 5 Other symptoms and signs involving the nervous and musculoskeletal systems (R29·6 Tendency to fall)
#> 6       Other disorders of urinary system (includes urinary tract infection and urinary incontinence)
#>   weight
#> 1    7.1
#> 2    4.4
#> 3    4.0
#> 4    3.7
#> 5    3.6
#> 6    3.2
```

The dataset contains 109 ICD-10 categories and their corresponding
weights.

## Summary

In this tutorial, you learned how to:

1.  Prepare long-format ICD diagnosis data.
2.  Validate and standardise diagnosis codes.
3.  Calculate HFRS.
4.  Calculate Charlson scores.
5.  Calculate Elixhauser scores.
6.  Generate binary comorbidity indicators.
7.  Calculate multiple scores together.

The package also provides a flexible framework for custom ICD mappings
and scoring weights.
