# Create HFRS Diagnosis Indicator Matrix

Creates binary indicators for Hospital Frailty Risk Score (HFRS) ICD-10
categories using the Gilbert reference weights or a user-supplied
mapping.

## Usage

``` r
hfrs_matrix(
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

  Optional ICD mapping data frame containing code, condition, and
  match_type. If NULL, the Gilbert HFRS categories are used.

- weights:

  A data frame containing icd_code and weight columns. Defaults to the
  bundled Gilbert weights.

## Value

A data frame with one row per identifier and one binary indicator column
per HFRS category.

## Details

Each ICD category is counted at most once per identifier. Identifiers
without matching diagnoses receive zero indicators.

## Examples

``` r
diagnoses <- data.frame(
  id = c("P001", "P001", "P002"),
  code = c("F000", "G810", "F001")
)

hfrs_matrix(diagnoses)
#>     id F00 G81 G30 I69 R29 N39 F05 W19 S00 R31 B96 R41 R26 I67 R56 R40 T83 S06
#> 1 P001   1   1   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0
#> 2 P002   1   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0
#>   S42 E87 M25 E86 R54 Z50 F03 W18 Z75 F01 S80 L03 H54 E53 Z60 G20 R55 S22 K59
#> 1   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0
#> 2   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0
#>   N17 L89 Z22 B95 L97 R44 K26 I95 N19 A41 Z87 J96 X59 M19 G40 M81 S72 S32 E16
#> 1   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0
#> 2   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0
#>   R94 N18 R33 R69 N28 R32 G31 Y95 S09 R45 G45 Z74 M79 W06 S01 A04 A09 J18 J69
#> 1   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0
#> 2   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0
#>   R47 E55 Z93 R02 R63 H91 W10 W01 E05 M41 R13 Z99 U80 M80 K92 I63 N20 F10 Y84
#> 1   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0
#> 2   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0
#>   R00 J22 Z73 R79 Z91 S51 F32 M48 E83 M15 D64 L08 R11 K52 R50
#> 1   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0
#> 2   0   0   0   0   0   0   0   0   0   0   0   0   0   0   0
```
